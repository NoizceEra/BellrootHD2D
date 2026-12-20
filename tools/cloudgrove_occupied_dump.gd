extends SceneTree
## Dumps every cell of Cloudgrove that holds scenery (built with the shape carving switched OFF), to
## res://data/cloudgrove_occupied.json. cloudgrove_shape.gd uses it so bays and cuts never undercut a building or prop.
## Re-run after moving scenery:  godot --path . --script res://tools/cloudgrove_occupied_dump.gd
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	load("res://scripts/cloudgrove_shape.gd").disabled = true
	root.size = Vector2i(1280, 720)
	var w: Node = load("res://main.tscn").instantiate()
	root.add_child(w)
	var g: Node = w.game
	g.save_path = "user://occupied_dump.json"
	g.new_game("bellstaff")
	if w.arrival != null:
		w.arrival.elapsed = 999.0
		w.arrival._process(0.01)
	var cg = load("res://scripts/cloudgrove.gd")
	g.player.global_position = cg.CENTRE + Vector3(0, 0, 15)
	await create_timer(2.0).timeout
	var cells := {}
	var rim_names := {}
	var stack: Array = [w]
	var count := 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if not (n is MeshInstance3D):
			continue
		var m := n as MeshInstance3D
		if m.mesh == null or m.name.begins_with("IslandGround") or m.name == "IslandRoots":
			continue
		var box: AABB = m.global_transform * m.get_aabb()
		if box.end.y < 0.05 or box.position.y > 14.0:
			continue
		var lx0: float = box.position.x - cg.CENTRE.x
		var lz0: float = box.position.z - cg.CENTRE.z
		var lx1: float = box.end.x - cg.CENTRE.x
		var lz1: float = box.end.z - cg.CENTRE.z
		if lx1 < -80 or lx0 > 290 or lz1 < -90 or lz0 > 60:
			continue
		if (lx1 - lx0) * (lz1 - lz0) > 160.0:
			continue
		count += 1
		# small, low things (lamp posts, bushes, trees, planters) are movable: the shape slides them inward, so they do not block a cut
		var movable: bool = (lx1 - lx0) <= 2.6 and (lz1 - lz0) <= 2.6 and box.end.y <= 3.4
		var cxm := (lx0 + lx1) * 0.5
		var czm := (lz0 + lz1) * 0.5
		for rr in cg.ISLES + cg.WILDS:
			var rc: Rect2 = rr
			if rc.has_point(Vector2(cxm, czm)):
				var ed := minf(minf(cxm - rc.position.x, rc.end.x - cxm), minf(czm - rc.position.y, rc.end.y - czm))
				if ed < 3.0:
					var key2 := "%s %.1fx%.1fx%.1f y%.1f" % [m.mesh.get_class(), snappedf(box.size.x, 0.1), snappedf(box.size.y, 0.1), snappedf(box.size.z, 0.1), snappedf(box.position.y, 0.5)]
					rim_names[key2] = int(rim_names.get(key2, 0)) + 1
		if movable:
			continue
		for x in range(floori(lx0), floori(lx1) + 1):
			for z in range(floori(lz0), floori(lz1) + 1):
				cells["%d,%d" % [x, z]] = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data"))
	var f := FileAccess.open("res://data/cloudgrove_occupied.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(cells.keys()))
	f.close()
	var top := rim_names.keys()
	top.sort_custom(func(a, b): return rim_names[a] > rim_names[b])
	for k in top.slice(0, 25):
		print("RIM ", rim_names[k], " ", k)
	print("OCCUPIED meshes=%d cells=%d" % [count, cells.size()])
	quit()
