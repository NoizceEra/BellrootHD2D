extends SceneTree
## Kit-landmark cell join smoke (placement 2026-12-19): scenery kit
## landmarks were 221 unnamed one-surface ArrayMesh pieces sharing two
## vertex-colour materials, each its own in-frustum draw (17/20/12
## surfaces at orchard/roots/fogwood). StaticBatch.join_kit_landmarks
## joins them per 16 m cell + material, keeping 58+6 range and
## shadow-off. Guards: named/meta/shadow-casting/primitive pieces and
## singleton cells stay exactly as authored; vertex colours survive.
const StaticBatch := preload("res://scripts/static_batch.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("FAIL: " + label)


func _landmark(parent: Node3D, at: Vector3, mat: Material,
		colour: Color) -> MeshInstance3D:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = PackedVector3Array(
		[Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	data[Mesh.ARRAY_NORMAL] = PackedVector3Array(
		[Vector3.BACK, Vector3.BACK, Vector3.BACK])
	data[Mesh.ARRAY_COLOR] = PackedColorArray([colour, colour, colour])
	data[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.visibility_range_end = 58.0
	mi.visibility_range_end_margin = 6.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _init() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	var other := StandardMaterial3D.new()
	other.vertex_color_use_as_albedo = true

	# Three same-material pieces in one 16 m cell join into one cell;
	# a fourth whose material is a distinct but property-identical
	# object joins too (material-fingerprint grouping, placement
	# 2026-12-19 08:15 — per-kit vertex materials are exactly this).
	var host := Node3D.new()
	get_root().add_child(host)
	_landmark(host, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host, Vector3(2, 0, 2), mat, Color.GREEN)
	_landmark(host, Vector3(3, 0, 3), mat, Color.BLUE)
	_landmark(host, Vector3(4, 0, 4), other, Color.WHITE)
	var joined := StaticBatch.join_kit_landmarks(host)
	check(joined == 4, "four pieces join across identical materials, got %d" % joined)
	var cells: Array = []
	for child in host.get_children():
		if child.has_meta("kit_landmark_cell"):
			cells.append(child)
	check(cells.size() == 1, "one joined cell, got %d" % cells.size())
	if cells.size() == 1:
		var cell := cells[0] as MeshInstance3D
		check(int(cell.get_meta("kit_landmark_cell")) == 4, "cell holds 4 pieces")
		check(cell.visibility_range_end == 58.0
			and cell.visibility_range_end_margin == 6.0, "cell keeps 58+6 range")
		check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"cell keeps shadow-off")
		check(cell.mesh.get_surface_count() == 1, "cell is one surface")
		var arrays := cell.mesh.surface_get_arrays(0)
		check((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 12,
			"cell bakes all 12 vertices")
		var colours := arrays[Mesh.ARRAY_COLOR] as PackedColorArray
		check(colours.size() == 12 and colours.has(Color.RED)
			and colours.has(Color.GREEN) and colours.has(Color.BLUE)
			and colours.has(Color.WHITE),
			"vertex colours survive the join")
		check(cell.mesh.surface_get_material(0) == mat
			or cell.mesh.surface_get_material(0) == other,
			"cell keeps an identical material")

	# A material differing in any property (roughness here) is its
	# own fingerprint: singleton in the cell, stays as authored.
	var host1b := Node3D.new()
	get_root().add_child(host1b)
	var rough := StandardMaterial3D.new()
	rough.vertex_color_use_as_albedo = true
	rough.roughness = 0.25
	_landmark(host1b, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host1b, Vector3(2, 0, 2), other, Color.RED)
	var lone := _landmark(host1b, Vector3(3, 0, 3), rough, Color.WHITE)
	check(StaticBatch.join_kit_landmarks(host1b) == 2,
		"identical pair joins beside roughness singleton")
	check(lone.get_parent() == host1b, "singleton-fingerprint piece stays")

	# Guards: named, meta, shadow-casting and primitive pieces in the
	# same cell never join, even beside a joinable pair.
	var host2 := Node3D.new()
	get_root().add_child(host2)
	_landmark(host2, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host2, Vector3(2, 0, 2), mat, Color.RED)
	var named := _landmark(host2, Vector3(3, 0, 3), mat, Color.RED)
	named.name = "NamedLandmark"
	var meta := _landmark(host2, Vector3(4, 0, 4), mat, Color.RED)
	meta.set_meta("keep", true)
	var caster := _landmark(host2, Vector3(5, 0, 5), mat, Color.RED)
	caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var prim := MeshInstance3D.new()
	prim.mesh = BoxMesh.new()
	prim.position = Vector3(6, 0, 6)
	prim.visibility_range_end = 58.0
	prim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host2.add_child(prim)
	var joined2 := StaticBatch.join_kit_landmarks(host2)
	check(joined2 == 2, "only the plain pair joins, got %d" % joined2)
	check(named.get_parent() == host2 and meta.get_parent() == host2
		and caster.get_parent() == host2 and prim.get_parent() == host2,
		"guarded pieces stay as authored")

	# Different cells never join across the boundary.
	var host3 := Node3D.new()
	get_root().add_child(host3)
	_landmark(host3, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host3, Vector3(40, 0, 1), mat, Color.RED)
	check(StaticBatch.join_kit_landmarks(host3) == 0,
		"cross-cell singletons do not join")
	check(host3.get_child_count() == 2, "cross-cell pieces stay")

	# Absorb-into-cell (opt wave 41): a shadow-off singleton in the
	# neighbouring cell bakes into the joined cell when the union
	# AABB stays <= 22 m diagonal and grows it <= 6 m; the cell
	# count does not grow and vertex colours survive.
	var host4 := Node3D.new()
	get_root().add_child(host4)
	_landmark(host4, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host4, Vector3(14, 0, 14), mat, Color.GREEN)
	var absorbed := _landmark(host4, Vector3(16.5, 0, 8), mat, Color.BLUE)
	check(StaticBatch.join_kit_landmarks(host4) == 3,
		"pair joins and singleton absorbs")
	check(not is_instance_valid(absorbed) or absorbed.get_parent() == null,
		"absorbed singleton removed from tree")
	var cells4: Array = []
	for child in host4.get_children():
		if child.has_meta("kit_landmark_cell"):
			cells4.append(child)
	check(cells4.size() == 1, "absorb keeps one cell, got %d" % cells4.size())
	if cells4.size() == 1:
		var cell4 := cells4[0] as MeshInstance3D
		check(int(cell4.get_meta("kit_landmark_cell")) == 3,
			"cell meta counts absorbed piece")
		var arrays4 := cell4.mesh.surface_get_arrays(0)
		check((arrays4[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 9,
			"absorbed vertices baked")
		check((arrays4[Mesh.ARRAY_COLOR] as PackedColorArray).has(Color.BLUE),
			"absorbed vertex colour survives")
		check(cell4.cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"absorb cell keeps shadow-off")

	# Absorb refusals: shadow-on singleton (caster AABB expansion
	# pulls cells into both PSSM splits) and a far singleton whose
	# union diagonal exceeds the cap stay as authored.
	var host5 := Node3D.new()
	get_root().add_child(host5)
	_landmark(host5, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host5, Vector3(14, 0, 14), mat, Color.GREEN)
	var caster5 := _landmark(host5, Vector3(16.5, 0, 8), mat, Color.BLUE)
	caster5.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var far5 := _landmark(host5, Vector3(40, 0, 40), mat, Color.WHITE)
	check(StaticBatch.join_kit_landmarks(host5) == 2,
		"only the pair joins beside absorb refusals")
	check(caster5.get_parent() == host5 and far5.get_parent() == host5,
		"shadow-on and far singletons stay as authored")

	# Call site stays wired after scenery builds.
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(main_src.contains(
		"StaticBatch.join_kit_landmarks(self, static_from, false, 58.0, -1.0, Lite.on())"),
		"main joins kit landmarks after scenery, Lite-aware")
	check(main_src.contains('g.has_meta("join_spread")'),
		"lite clamp spread-compensates joined cells")
	var stream_src := FileAccess.get_file_as_string("res://scripts/world_stream.gd")
	check(stream_src.contains("46.0-minf(spread,14.0)"),
		"lite flora patches spread-compensate range")

	# Lite join (QA 2026-12-21): absorb off (prims bind), origin at
	# member centroid, join_spread stamped for _lite_clamp. Same
	# layout as host4, where desktop absorbs the third piece.
	var host6 := Node3D.new()
	get_root().add_child(host6)
	_landmark(host6, Vector3(1, 0, 1), mat, Color.RED)
	_landmark(host6, Vector3(14, 0, 14), mat, Color.GREEN)
	var lone6 := _landmark(host6, Vector3(16.5, 0, 8), mat, Color.BLUE)
	check(StaticBatch.join_kit_landmarks(host6, 0, false, 58.0, -1.0, true) == 2,
		"lite pair joins, singleton does not absorb")
	check(lone6.get_parent() == host6, "lite singleton stays as authored")
	var cells6: Array = []
	for child in host6.get_children():
		if child.has_meta("kit_landmark_cell"):
			cells6.append(child)
	check(cells6.size() == 1, "lite one joined cell, got %d" % cells6.size())
	if cells6.size() == 1:
		var cell6 := cells6[0] as MeshInstance3D
		check(cell6.position.is_equal_approx(Vector3(7.5, 0, 7.5)),
			"lite cell origin is member centroid, got %s" % cell6.position)
		check(cell6.has_meta("join_spread")
			and is_equal_approx(float(cell6.get_meta("join_spread")),
				Vector2(6.5, 6.5).length()),
			"lite cell stamps join_spread, got %s" % cell6.get_meta("join_spread", -1))

	print("kit_landmark_join_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
