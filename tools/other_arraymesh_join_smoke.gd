extends SceneTree
## Other-ArrayMesh cell join smoke (placement 2026-12-19 06:15): after
## #356 joined kit landmarks, the next in-frustum family was the
## remaining unnamed ArrayMesh pieces (28 inst/53 surfaces orchard,
## 24/36 roots, 15/27 fogwood) — two-surface merged_prop_mesh props
## (vertex-colour + emissive, shadow ON) under plain unnamed _prop
## holders, pre-foundry landmarks, multi-surface GLB landmarks.
## StaticBatch.join_kit_landmarks now walks plain holders, groups by
## cast_shadow (10 m proximity clusters; grid cells regressed roots), and accepts
## colourless surfaces whose material ignores vertex colour.
## Guards locked here: meta holders (waterwheel) and meta pieces
## (float_rock) never join, transparent materials stay, shadow modes
## never mix in one cell, singletons stay whole. Split-remainder
## (10:15): a singleton sibling surface no longer blocks/cascades the
## join — multi-piece surfaces bake, the rest stays as a remainder.
const StaticBatch := preload("res://scripts/static_batch.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("FAIL: " + label)


## Two-surface prop like merged_prop_mesh output: vertex-colour body +
## colourless emissive surface, shadow on, 58+6 range.
func _prop(parent: Node3D, at: Vector3, body: Material, glow: Material,
		colour: Color) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	var body_data := []
	body_data.resize(Mesh.ARRAY_MAX)
	body_data[Mesh.ARRAY_VERTEX] = PackedVector3Array(
		[Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	body_data[Mesh.ARRAY_NORMAL] = PackedVector3Array(
		[Vector3.BACK, Vector3.BACK, Vector3.BACK])
	body_data[Mesh.ARRAY_COLOR] = PackedColorArray([colour, colour, colour])
	body_data[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, body_data)
	mesh.surface_set_material(0, body)
	var glow_data := []
	glow_data.resize(Mesh.ARRAY_MAX)
	glow_data[Mesh.ARRAY_VERTEX] = PackedVector3Array(
		[Vector3(0, 1, 0), Vector3(1, 1, 0), Vector3(0, 2, 0)])
	glow_data[Mesh.ARRAY_NORMAL] = PackedVector3Array(
		[Vector3.BACK, Vector3.BACK, Vector3.BACK])
	glow_data[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, glow_data)
	mesh.surface_set_material(1, glow)
	var holder := Node3D.new()
	holder.position = at
	parent.add_child(holder)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.visibility_range_end = 58.0
	mi.visibility_range_end_margin = 6.0
	holder.add_child(mi)
	return mi


func _cells(host: Node3D) -> Array:
	var out: Array = []
	for child in host.get_children():
		if child.has_meta("arraymesh_cell"):
			out.append(child)
	return out


func _init() -> void:
	var body := StandardMaterial3D.new()
	body.vertex_color_use_as_albedo = true
	var glow := StandardMaterial3D.new()
	glow.emission_enabled = true

	# Three nested shadow-on props in one 10 m cluster join per material:
	# 6 surfaces -> 2 cell surfaces, shadow/range preserved, holder
	# transforms and vertex colours baked, colourless glow white-filled.
	var host := Node3D.new()
	get_root().add_child(host)
	_prop(host, Vector3(1, 0, 1), body, glow, Color.RED)
	_prop(host, Vector3(2, 0, 2), body, glow, Color.GREEN)
	_prop(host, Vector3(3, 0, 3), body, glow, Color.BLUE)
	var joined := StaticBatch.join_kit_landmarks(host)
	check(joined == 3, "three nested props join, got %d" % joined)
	var cells := _cells(host)
	check(cells.size() == 2, "one cell per material, got %d" % cells.size())
	for cell_node in cells:
		var cell := cell_node as MeshInstance3D
		check(int(cell.get_meta("arraymesh_cell")) == 3, "cell holds 3 pieces")
		check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
			"shadow-on cell keeps casting")
		check(cell.visibility_range_end == 58.0
			and cell.visibility_range_end_margin == 6.0, "cell keeps 58+6 range")
		check(cell.mesh.get_surface_count() == 1, "cell is one surface")
		var arrays := cell.mesh.surface_get_arrays(0)
		check((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 9,
			"cell bakes all 9 vertices")
		check((arrays[Mesh.ARRAY_COLOR] as PackedColorArray).size() == 9,
			"cell colour array is complete")
		if cell.mesh.surface_get_material(0) == body:
			var colours := arrays[Mesh.ARRAY_COLOR] as PackedColorArray
			check(colours.has(Color.RED) and colours.has(Color.GREEN)
				and colours.has(Color.BLUE), "body vertex colours survive")

	# Guards: meta holder (animated waterwheel), meta piece
	# (tweened float_rock) and transparent material never join, even
	# beside a joinable pair in the same cell.
	var host2 := Node3D.new()
	get_root().add_child(host2)
	_prop(host2, Vector3(1, 0, 1), body, glow, Color.RED)
	_prop(host2, Vector3(2, 0, 2), body, glow, Color.RED)
	var wheel := _prop(host2, Vector3(3, 0, 3), body, glow, Color.RED)
	wheel.get_parent().set_meta("keep_unjoined", true)
	var rock := _prop(host2, Vector3(4, 0, 4), body, glow, Color.RED)
	rock.set_meta("keep_unjoined", true)
	var ghost_mat := StandardMaterial3D.new()
	ghost_mat.vertex_color_use_as_albedo = true
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var ghost := _prop(host2, Vector3(5, 0, 5), ghost_mat, glow, Color.RED)
	var joined2 := StaticBatch.join_kit_landmarks(host2)
	check(joined2 == 2, "only the plain pair joins, got %d" % joined2)
	check(wheel.get_parent() != null and wheel.get_parent() != null,
		"meta-holder piece stays")
	check(rock.get_parent() != null and ghost.get_parent() != null,
		"meta and transparent pieces stay")

	# Shadow modes never mix: a shadow-off twin beside a shadow-on
	# pair is a singleton in its own group and stays whole.
	var host3 := Node3D.new()
	get_root().add_child(host3)
	_prop(host3, Vector3(1, 0, 1), body, glow, Color.RED)
	_prop(host3, Vector3(2, 0, 2), body, glow, Color.RED)
	var off := _prop(host3, Vector3(3, 0, 3), body, glow, Color.RED)
	off.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	check(StaticBatch.join_kit_landmarks(host3) == 2,
		"shadow-on pair joins without the shadow-off twin")
	check(off.get_parent() != null, "shadow-off singleton stays whole")

	# Animated opt-outs stay wired at their creation sites.
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(main_src.contains("wheel.set_meta(\"keep_unjoined\""),
		"waterwheel opts out of the join")
	var scenery_src := FileAccess.get_file_as_string("res://scripts/scenery.gd")
	check(scenery_src.contains("rock.set_meta(\"keep_unjoined\""),
		"float_rock opts out of the join")

	# Material-fingerprint grouping (placement 2026-12-19 08:15): two
	# prop types whose body/glow materials are distinct objects with
	# identical properties (per-kit vertex materials, per-prop baked
	# duplicates) join across types — 4 surfaces -> 2 cells, prims
	# identical (2 tris per cell), colours preserved.
	var host4 := Node3D.new()
	get_root().add_child(host4)
	var body_b := body.duplicate() as StandardMaterial3D
	var glow_b := glow.duplicate() as StandardMaterial3D
	check(body_b != body and glow_b != glow, "cross-type materials are distinct objects")
	_prop(host4, Vector3(1, 0, 1), body, glow, Color.RED)
	_prop(host4, Vector3(2, 0, 2), body_b, glow_b, Color.GREEN)
	check(StaticBatch.join_kit_landmarks(host4) == 2,
		"identical-material props join across types")
	var cells4 := _cells(host4)
	check(cells4.size() == 2, "cross-type join makes 2 cells, got %d" % cells4.size())
	for cell_node in cells4:
		var cell := cell_node as MeshInstance3D
		var arrays := cell.mesh.surface_get_arrays(0)
		check((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 6
			and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() == 6,
			"cross-type cell prims identical (2 tris)")
		check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			and cell.visibility_range_end == 58.0
			and cell.visibility_range_end_margin == 6.0,
			"cross-type cell keeps shadow + 58+6 range")
		if (cell.mesh.surface_get_material(0) as StandardMaterial3D).vertex_color_use_as_albedo:
			var colours := arrays[Mesh.ARRAY_COLOR] as PackedColorArray
			check(colours.has(Color.RED) and colours.has(Color.GREEN),
				"cross-type vertex colours survive")

	# Fingerprint separation + split-remainder (10:15): a body differing
	# only in roughness must not merge, but the identical glow surfaces
	# still join (4 surfaces -> 1 glow cell + 2 one-surface remainders);
	# neither prop is fully removed, so the return count stays 0.
	var host5 := Node3D.new()
	get_root().add_child(host5)
	var body_rough := body.duplicate() as StandardMaterial3D
	body_rough.roughness = 0.25
	_prop(host5, Vector3(1, 0, 1), body, glow, Color.RED)
	var rough_prop := _prop(host5, Vector3(2, 0, 2), body_rough, glow_b, Color.RED)
	check(StaticBatch.join_kit_landmarks(host5) == 0,
		"roughness-differing bodies never fully join")
	check(rough_prop.get_parent() != null
		and rough_prop.mesh.get_surface_count() == 1
		and rough_prop.mesh.surface_get_material(0) == body_rough,
		"roughness twin keeps only its body as remainder")
	check(_cells(host5).size() == 1, "identical glows still join into one cell")
	var host5b := Node3D.new()
	get_root().add_child(host5b)
	var glow_hot := glow.duplicate() as StandardMaterial3D
	glow_hot.emission_energy_multiplier = 2.0
	_prop(host5b, Vector3(1, 0, 1), body, glow, Color.RED)
	var hot_prop := _prop(host5b, Vector3(2, 0, 2), body_b, glow_hot, Color.RED)
	check(StaticBatch.join_kit_landmarks(host5b) == 0,
		"emission-energy-differing glows never fully join")
	check(hot_prop.get_parent() != null
		and hot_prop.mesh.get_surface_count() == 1
		and hot_prop.mesh.surface_get_material(0) == glow_hot,
		"emission twin keeps only its glow as remainder")
	check(_cells(host5b).size() == 1, "identical bodies still join into one cell")

	# cast_shadow separation inside shadow-on: a DOUBLE_SIDED twin
	# beside an ON pair stays whole instead of baking into ON.
	var host6 := Node3D.new()
	get_root().add_child(host6)
	_prop(host6, Vector3(1, 0, 1), body, glow, Color.RED)
	_prop(host6, Vector3(2, 0, 2), body_b, glow_b, Color.RED)
	var doubles := _prop(host6, Vector3(3, 0, 3), body, glow, Color.RED)
	doubles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	check(StaticBatch.join_kit_landmarks(host6) == 2,
		"shadow-on pair joins without the double-sided twin")
	check(doubles.get_parent() != null
		and doubles.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"double-sided twin stays whole")


	# Split-remainder (placement 2026-12-19 10:15): two props sharing a
	# body material but each carrying a unique glow. Before, the
	# singleton glows blocked the whole join (cascade); now bodies bake
	# into one cell and each prop stays with a one-surface remainder:
	# 6 surfaces -> 4, prims identical, remainder verbatim,
	# shadow/range preserved, and a SHARED authored mesh (the
	# merged_prop_mesh cache case) is never mutated.
	var host7 := Node3D.new()
	get_root().add_child(host7)
	var glow_c := glow.duplicate() as StandardMaterial3D
	glow_c.emission_energy_multiplier = 3.0
	var shared := _prop(host7, Vector3(1, 0, 1), body, glow, Color.RED)
	var shared_mesh := shared.mesh
	var glow_d := glow.duplicate() as StandardMaterial3D
	glow_d.emission_energy_multiplier = 4.0
	var twin := _prop(host7, Vector3(2, 0, 2), body_b, glow_d, Color.BLUE)
	var odd := _prop(host7, Vector3(3, 0, 3), body_b, glow_c, Color.GREEN)
	check(StaticBatch.join_kit_landmarks(host7) == 0,
		"split-remainder removes no piece outright")
	var cells7 := _cells(host7)
	check(cells7.size() == 1, "shared bodies bake into one cell, got %d" % cells7.size())
	if cells7.size() == 1:
		var cell_arrays := (cells7[0] as MeshInstance3D).mesh.surface_get_arrays(0)
		check((cell_arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() == 9,
			"body cell bakes 3 tris (prims identical)")
		check((cells7[0] as MeshInstance3D).cast_shadow
			== GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			and (cells7[0] as MeshInstance3D).visibility_range_end == 58.0,
			"body cell keeps shadow + 58 m range")
	check(shared.mesh != shared_mesh and shared.mesh.get_surface_count() == 1
		and shared.mesh.surface_get_material(0) == glow,
		"remainder holds only the unjoined glow")
	check(twin.mesh.get_surface_count() == 1
		and twin.mesh.surface_get_material(0) == glow_d,
		"twin keeps only its unique glow")
	check(shared_mesh.get_surface_count() == 2,
		"shared authored mesh is never mutated")
	check(odd.mesh.get_surface_count() == 1
		and odd.mesh.surface_get_material(0) == glow_c,
		"unique-glow prop keeps only its glow")
	check(shared.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		and shared.visibility_range_end == 58.0
		and shared.visibility_range_end_margin == 6.0,
		"remainder piece keeps shadow + 58+6 range")
	var total_surfaces := cells7.size()
	for piece in [shared, twin, odd]:
		total_surfaces += piece.mesh.get_surface_count()
	check(total_surfaces == 4, "6 authored surfaces -> 4 after split join, got %d" % total_surfaces)

	# Named scenic opt-in (placement 2026-12-19 11:15): vista
	# ScenicDetail/CulturalSilhouette pieces are named under a named,
	# grouped holder, so the default world sweep must still never
	# touch them; only the holder's own named_scenic call joins them
	# (shadow-off 10 m proximity clusters). Meta stays excluded.
	var host8 := Node3D.new()
	host8.name = "Vista_Test"
	host8.add_to_group("bellroot_regional_vistas")
	get_root().add_child(host8)
	var scenic_a := _prop(host8, Vector3(1, 0, 1), body, glow, Color.RED)
	scenic_a.name = "ScenicDetail_0"
	scenic_a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var scenic_b := _prop(host8, Vector3(2, 0, 2), body_b, glow_b, Color.GREEN)
	scenic_b.name = "CulturalSilhouette_0"
	scenic_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var scenic_meta := _prop(host8, Vector3(3, 0, 3), body, glow, Color.BLUE)
	scenic_meta.name = "IdentityLandmark"
	scenic_meta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scenic_meta.set_meta("keep_unjoined", true)
	check(StaticBatch.join_kit_landmarks(host8) == 0,
		"default sweep never joins named scenic pieces")
	check(scenic_a.get_parent() != null and scenic_b.get_parent() != null,
		"named scenic pieces untouched by default sweep")
	check(StaticBatch.join_kit_landmarks(host8, 0, true) == 2,
		"named_scenic opt-in joins the named pair")
	var cells8 := _cells(host8)
	check(cells8.size() == 2, "named scenic join makes 2 cells, got %d" % cells8.size())
	for cell_node in cells8:
		var cell := cell_node as MeshInstance3D
		check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			and cell.visibility_range_end == 58.0
			and cell.visibility_range_end_margin == 6.0,
			"named scenic cell keeps shadow-off + 58+6 range")
	check(scenic_meta.get_parent() != null
		and scenic_meta.mesh.get_surface_count() == 2,
		"meta scenic piece stays whole under opt-in")
	check(host8.is_in_group("bellroot_regional_vistas"),
		"vista holder group untouched by scenic join")
	var vistas_src := FileAccess.get_file_as_string("res://scripts/region_vistas.gd")
	check(vistas_src.contains("StaticBatch.join_kit_landmarks(holder, 0, true)"),
		"region_vistas opts each holder into the named scenic join")

	print("other_arraymesh_join_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
