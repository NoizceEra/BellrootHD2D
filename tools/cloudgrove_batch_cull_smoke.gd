extends SceneTree
## CloudgroveBatch cell recentre + range cull (placement 2026-12-21):
## batch nodes used to sit at the world origin with no visibility
## range, so every 40 m chunk drew from anywhere. Synthetic two-chunk
## world: nodes must recentre on their cell, carry the 58+spread
## cull, and preserve every vertex's world position exactly.
## Run: godot --headless --path . --script res://tools/cloudgrove_batch_cull_smoke.gd
const Batch := preload("res://scripts/cloudgrove_batch.gd")

var _done := false

func _process(_delta: float) -> bool:
	if not _done:
		_done = true
		_run()
	return true

func _run() -> void:
	var fails := 0
	var checks := 0
	var centre := Vector3(1000, 0, 500)
	var world := Node3D.new()
	root.add_child(world)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	var box := BoxMesh.new()
	box.size = Vector3(1, 2, 1)
	box.material = mat
	var clusters := [Vector3(-90, 1, 10), Vector3(90, 1, 30)]
	var want_verts := 0
	for c in clusters:
		for i in 6:
			var mi := MeshInstance3D.new()
			mi.name = "Post"
			mi.mesh = box
			mi.position = centre + c + Vector3(float(i % 3) * 4.0 - 4.0, 0, float(i / 3) * 6.0 - 3.0)
			world.add_child(mi)
			want_verts += (box.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	# A range-culled prim must stay unmerged (eligibility guard).
	var keep := MeshInstance3D.new()
	keep.name = "Post"
	keep.mesh = box
	keep.position = centre + Vector3(0, 1, 0)
	keep.visibility_range_end = 58.0
	world.add_child(keep)
	var res: Dictionary = Batch.batch(world, centre)
	checks += 1
	if int(res.merged) != 12:
		fails += 1
		print("merged ", res.merged, " want 12")
	checks += 1
	if int(res.batches) != 2:
		fails += 1
		print("batches ", res.batches, " want 2")
	checks += 1
	if not is_instance_valid(keep) or keep.get_parent() != world:
		fails += 1
		print("range-culled prim was merged")
	var got_verts := 0
	var seen := []
	for n in world.get_children():
		# Duplicate "CloudgroveBatch" names auto-rename to
		# @MeshInstance3D@N on add_child; identify by ArrayMesh + cull.
		if not (n is MeshInstance3D) or not ((n as MeshInstance3D).mesh is ArrayMesh):
			continue
		var node := n as MeshInstance3D
		seen.append(node)
		var arrays: Array = node.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		got_verts += verts.size()
		checks += 1
		if node.position.distance_to(Vector3.ZERO) < 100.0:
			fails += 1
			print("batch node near origin ", node.position)
		checks += 1
		if node.visibility_range_end < 58.0 or node.visibility_range_end > 90.0 or node.visibility_range_end_margin != 6.0:
			fails += 1
			print("batch cull end=", node.visibility_range_end, " margin=", node.visibility_range_end_margin)
		# World-space vertex centroid must sit inside its own cluster.
		var centroid := Vector3.ZERO
		for v in verts:
			centroid += node.position + v
		centroid /= float(verts.size())
		checks += 1
		var near := false
		for c in clusters:
			if centroid.distance_to(centre + c) < 8.0:
				near = true
		if not near:
			fails += 1
			print("batch centroid off-cluster ", centroid)
		# Node position is the cell centre: local verts centred on it.
		var lo := verts[0]
		var hi := verts[0]
		for v in verts:
			lo = lo.min(v)
			hi = hi.max(v)
		checks += 1
		if ((lo + hi) * 0.5).length() > 0.01:
			fails += 1
			print("local verts not centred ", (lo + hi) * 0.5)
	checks += 1
	if seen.size() != 2:
		fails += 1
		print("batch nodes ", seen.size())
	checks += 1
	if got_verts != want_verts:
		fails += 1
		print("verts ", got_verts, " want ", want_verts)
	print("CLOUDBATCH checks=", checks, " failures=", fails, " merged=", res.merged, " batches=", res.batches, " verts=", got_verts)
	quit(1 if fails > 0 else 0)
