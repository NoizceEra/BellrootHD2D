extends SceneTree
## Room-props join lock (placement 2026-12-21): interior kit props
## (named *_kind/*_room GLB holders, shared vertex-colour override,
## shadow off) join into one surface in room_stream.ensure, after
## StaticBatch.merge. Synthetic cases pin the signature + refusals;
## real rooms pin kinds joined, no holders left, colliders intact.
const Main := preload("res://main.tscn")
const StaticBatch := preload("res://scripts/static_batch.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
func _initialize() -> void: call_deferred("run")
func _vc_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	return mat
func _prop(parent: Node, kind: String, at: Vector3, mat: Material,
		colour: Color, with_colour := true) -> Node3D:
	var holder := Node3D.new()
	holder.name = "SyntheticInterior_" + kind
	holder.position = at
	holder.set_meta("synthetic_kind", kind)
	holder.set_meta("synthetic_room", "inn")
	parent.add_child(holder)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = PackedVector3Array(
		[Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	data[Mesh.ARRAY_NORMAL] = PackedVector3Array(
		[Vector3.BACK, Vector3.BACK, Vector3.BACK])
	if with_colour:
		data[Mesh.ARRAY_COLOR] = PackedColorArray([colour, colour, colour])
	data[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = mat
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(piece)
	return holder
func _synthetic() -> void:
	var mat := _vc_material()
	var host := Node3D.new()
	root.add_child(host)
	_prop(host, "alpha", Vector3(0, 0, 170), mat, Color.RED)
	_prop(host, "beta", Vector3(4, 0, 170), mat, Color.GREEN)
	_prop(host, "gamma", Vector3(-4, 0, 174), mat, Color.BLUE)
	var extra := _prop(host, "extra_meta", Vector3(0, 0, 180), mat, Color.WHITE)
	extra.set_meta("keep", true)
	var hidden := _prop(host, "hidden", Vector3(2, 0, 180), mat, Color.WHITE)
	hidden.visible = false
	var caster := _prop(host, "caster", Vector3(4, 0, 180), mat, Color.WHITE)
	(caster.get_child(0) as MeshInstance3D).cast_shadow = \
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var plain := _prop(host, "colourless", Vector3(6, 0, 180), mat,
		Color.WHITE, false)
	var grouped := _prop(host, "grouped", Vector3(8, 0, 180), mat, Color.WHITE)
	grouped.add_to_group("room_props_smoke")
	var ranged := _prop(host, "ranged", Vector3(10, 0, 180), mat, Color.WHITE)
	(ranged.get_child(0) as MeshInstance3D).visibility_range_end = 58.0
	check(StaticBatch.join_room_props(host) == 3, "three signature props join")
	var joined := host.get_node_or_null("RoomPropsJoined") as MeshInstance3D
	check(joined != null, "joined node present")
	if joined != null:
		check(joined.mesh.get_surface_count() == 1, "one surface")
		check(joined.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"shadow stays off")
		check(joined.visibility_range_end == 0.0, "range stays 0")
		check(joined.material_override == mat, "shared material kept")
		var kinds: Array = joined.get_meta("room_props_joined")
		check(kinds.size() == 3 and kinds.has("alpha") and kinds.has("beta")
			and kinds.has("gamma"), "kinds meta complete: %s" % [kinds])
		var arrays := joined.mesh.surface_get_arrays(0)
		var verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		check(verts.size() == 9, "all 9 verts baked, got %d" % verts.size())
		var colours := arrays[Mesh.ARRAY_COLOR] as PackedColorArray
		check(colours.has(Color.RED) and colours.has(Color.GREEN)
			and colours.has(Color.BLUE), "vertex colours survive")
		# Baked around the holder centroid: world verts = position + local.
		var world_min := Vector3.INF
		var world_max := -Vector3.INF
		for v in verts:
			world_min = world_min.min(joined.position + v)
			world_max = world_max.max(joined.position + v)
		check(world_min.is_equal_approx(Vector3(-4, 0, 170)),
			"world min preserved: %s" % world_min)
		check(world_max.is_equal_approx(Vector3(5, 1, 174)),
			"world max preserved: %s" % world_max)
	for refused in [extra, hidden, caster, plain, grouped, ranged]:
		check(refused.get_parent() == host,
			"refused holder left whole: " + refused.name)
	check(StaticBatch.join_room_props(host) == 0, "second join is a no-op")
	root.remove_child(host)
	host.free()
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() \
			or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	_synthetic()
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	# room id -> minimum kinds joined (measured 2026-12-21, floor only:
	# new kit batches raise it, a join regression drops below).
	var rooms := {"inn": 12, "bellkeeper_cottage": 11, "lodge_amber": 10,
		"aether_windhouse": 12, "lebellia_guildhall": 14,
		"seedroot_burrow": 2}
	for id in rooms:
		w.room_stream.ensure(id)
		await process_frame
		check(w.room_stream.live.has(id), id + " live")
		if not w.room_stream.live.has(id):
			continue
		var group: Node = w.room_stream.live[id]
		var joined_nodes: Array = []
		var holders_left := 0
		for child in group.get_children():
			if child.has_meta("room_props_joined"):
				joined_nodes.append(child)
			for key in child.get_meta_list():
				if str(key).ends_with("_kind"):
					holders_left += 1
		check(joined_nodes.size() == 1,
			"%s exactly one joined node, got %d" % [id, joined_nodes.size()])
		check(holders_left == 0,
			"%s no unjoined prop holders, got %d" % [id, holders_left])
		if joined_nodes.size() == 1:
			var node := joined_nodes[0] as MeshInstance3D
			var kinds: Array = node.get_meta("room_props_joined")
			print("room_props_join %s kinds=%d" % [id, kinds.size()])
			check(kinds.size() >= rooms[id],
				"%s kinds %d >= %d" % [id, kinds.size(), rooms[id]])
			check(node.mesh.get_surface_count() == 1, id + " one surface")
			check(node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				id + " shadow off")
			check(node.visibility_range_end == 0.0, id + " range 0")
		var colliders := group.find_children("*", "StaticBody3D", true, false)
		check(colliders.size() > 0, id + " colliders intact: %d" % colliders.size())
	# refresh_home still swaps Furnishings after the join.
	w.room_stream.refresh_home()
	await process_frame
	var home: Node = w.room_stream.live["bellkeeper_cottage"]
	check(home.get_node_or_null("Furnishings") != null,
		"refresh_home Furnishings intact")
	check(home.get_node_or_null("RoomPropsJoined") != null,
		"home joined node survives refresh_home")
	# Unload + re-ensure re-joins exactly once (no double-join).
	w.room_stream.current = ""
	w.room_stream.trim_for_travel()
	await process_frame
	check(not w.room_stream.live.has("inn"), "inn unloaded")
	w.room_stream.ensure("inn")
	await process_frame
	var inn: Node = w.room_stream.live["inn"]
	var rejoined := 0
	for child in inn.get_children():
		if child.has_meta("room_props_joined"):
			rejoined += 1
	check(rejoined == 1, "re-ensure joins once, got %d" % rejoined)
	var src := FileAccess.get_file_as_string("res://scripts/room_stream.gd")
	check("StaticBatch.join_room_props(group)" in src, "join wired in room_stream")
	check(src.find("StaticBatch.merge(group)") \
		< src.find("StaticBatch.join_room_props(group)"),
		"join runs after merge")
	print("room_props_join_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
