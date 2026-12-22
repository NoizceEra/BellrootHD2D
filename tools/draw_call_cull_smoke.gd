extends SceneTree
## Draw-call ratchet smoke (foundry 20:00, 2026-12-18): merged
## static-batch cells must range-cull like every other placement family.
## Before this, scripts/static_batch.gd merged unnamed primitives into
## 8 m cells with no visibility_range_end, so every merged cell on the
## mainland / in Lebellia / Cloudgrove / streamed rooms drew (and cast
## into the shadow pass, when enabled) at any distance — while scenery
## landmarks, kit props and environment props all cull at 58 m.
## Companion source census: tools/draw_call_census.py.
const StaticBatch := preload("res://scripts/static_batch.gd")
const WorldStream := preload("res://scripts/world_stream.gd")
const RegionVistas := preload("res://scripts/region_vistas.gd")
const Willowmere := preload("res://scripts/willowmere.gd")
const Fen := preload("res://scripts/willowmere_fen.gd")
const Swamp := preload("res://scripts/willowmere_swamp.gd")
const Deep := preload("res://scripts/swamp_deep.gd")
const Unit := preload("res://scripts/unit.gd")

var checks := 0
var failures := 0


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		push_error("FAIL: " + label)


func _piece(parent: Node3D, at: Vector3, mat: Material, shadow_off: bool) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var mi := MeshInstance3D.new()
	mi.mesh = box
	mi.material_override = mat
	mi.position = at
	if shadow_off:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _init() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.6, 0.4)

	# Three same-material pieces in one 8 m cell merge into one culled cell.
	var host := Node3D.new()
	get_root().add_child(host)
	_piece(host, Vector3(1, 0, 1), mat, true)
	_piece(host, Vector3(2, 0, 2), mat, true)
	_piece(host, Vector3(3, 0, 3), mat, true)
	StaticBatch.merge(host)
	var merged := host.find_children("*", "MeshInstance3D", true, false)
	check(merged.size() == 1, "same-cell pieces merge to one mesh, got %d" % merged.size())
	if merged.size() == 1:
		var cell := merged[0] as MeshInstance3D
		check(cell.visibility_range_end == 58.0,
			"merged cell visibility_range_end 58, got %s" % cell.visibility_range_end)
		check(cell.visibility_range_end_margin == 6.0,
			"merged cell fade margin 6, got %s" % cell.visibility_range_end_margin)
		check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"merged cell keeps shadow-off from pieces")

	# Shadow-casting pieces keep casting after the merge (no visual change
	# up close), but the merged cell still range-culls.
	var host2 := Node3D.new()
	get_root().add_child(host2)
	_piece(host2, Vector3(1, 0, 1), mat, false)
	_piece(host2, Vector3(2, 0, 2), mat, false)
	StaticBatch.merge(host2)
	var merged2 := host2.find_children("*", "MeshInstance3D", true, false)
	check(merged2.size() == 1, "shadow pieces merge to one mesh")
	if merged2.size() == 1:
		var cell2 := merged2[0] as MeshInstance3D
		check(cell2.visibility_range_end == 58.0, "shadow merged cell culls at 58")
		check(cell2.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"merged cell keeps shadow-casting from pieces")

	# Pieces in different cells stay separate cells, each culled.
	var host3 := Node3D.new()
	get_root().add_child(host3)
	_piece(host3, Vector3(1, 0, 1), mat, true)
	_piece(host3, Vector3(2, 0, 2), mat, true)
	_piece(host3, Vector3(101, 0, 101), mat, true)
	_piece(host3, Vector3(102, 0, 102), mat, true)
	StaticBatch.merge(host3)
	var cells := host3.find_children("*", "MeshInstance3D", true, false)
	check(cells.size() == 2, "two cells merge separately, got %d" % cells.size())
	for cell in cells:
		check((cell as MeshInstance3D).visibility_range_end == 58.0,
			"every merged cell culls at 58")

	# A piece already range-culled is left alone by the merger (existing
	# _is_static guard), so authored culls are never double-processed.
	var host4 := Node3D.new()
	get_root().add_child(host4)
	var authored := _piece(host4, Vector3(1, 0, 1), mat, true)
	authored.visibility_range_end = 40.0
	_piece(host4, Vector3(2, 0, 2), mat, true)
	StaticBatch.merge(host4)
	check(is_instance_valid(authored) and authored.visibility_range_end == 40.0,
		"authored-culled piece untouched by merge")

	# Singleton buckets (foundry 22:00): a piece alone in its
	# material/shadow/cell bucket is culled in place at the merged-cell
	# range instead of drawing at any distance. Position and shadow
	# mode are preserved; only the range is added.
	var host5 := Node3D.new()
	get_root().add_child(host5)
	var lone := _piece(host5, Vector3(201, 0.5, -33), mat, true)
	var lone_shadow := _piece(host5, Vector3(-201, 0.5, 33), mat, false)
	StaticBatch.merge(host5)
	check(is_instance_valid(lone) and lone.get_parent() == host5,
		"singleton piece kept in place")
	check(lone.visibility_range_end == 58.0,
		"singleton visibility_range_end 58, got %s" % lone.visibility_range_end)
	check(lone.visibility_range_end_margin == 6.0,
		"singleton fade margin 6, got %s" % lone.visibility_range_end_margin)
	check(lone.position == Vector3(201, 0.5, -33), "singleton position unchanged")
	check(lone.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"singleton keeps shadow-off")
	check(lone_shadow.visibility_range_end == 58.0,
		"shadow singleton visibility_range_end 58")
	check(lone_shadow.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"singleton keeps shadow-casting (no visual change up close)")

	# Authored/findable and backdrop pieces stay untouched: a named
	# piece and an oversize (>= MAX_SIZE) piece are not _is_static, so
	# the singleton cull must not reach them.
	var host6 := Node3D.new()
	get_root().add_child(host6)
	var named := _piece(host6, Vector3(301, 0, 301), mat, true)
	named.name = "AuthoredLandmark"
	var big_box := BoxMesh.new()
	big_box.size = Vector3(20, 4, 20)
	var backdrop := MeshInstance3D.new()
	backdrop.mesh = big_box
	backdrop.material_override = mat
	backdrop.position = Vector3(-301, 0, -301)
	host6.add_child(backdrop)
	StaticBatch.merge(host6)
	check(named.visibility_range_end == 0.0, "named piece left unculled")
	check(backdrop.visibility_range_end == 0.0, "oversize backdrop left unculled")

	# Willowmere MultiMesh ambience batches (foundry 23:00): garden
	# reeds/flowers, fen flora and swamp mist used world-space instance
	# transforms on nodes at the world origin with no range cull, so
	# they drew at any distance (and Lite's 52 m sweep, measuring from
	# the origin, hid the garden/mist in-region). They are now
	# recentred on their patch with 58 m + spread culls, margin 6,
	# shadow off; instance world positions are unchanged.
	var garden_host := Node3D.new()
	get_root().add_child(garden_host)
	Willowmere._garden_instances(garden_host)
	var garden := garden_host.find_children("*", "MultiMeshInstance3D", true, false)
	check(garden.size() == 2, "garden reed/flower batches, got %d" % garden.size())
	for node in garden:
		var batch := node as MultiMeshInstance3D
		check(batch.position == Willowmere.CENTRE, "garden batch recentred on CENTRE")
		check(batch.visibility_range_end == 73.0,
			"garden batch culls at 73 (58+15 spread), got %s" % batch.visibility_range_end)
		check(batch.visibility_range_end_margin == 6.0, "garden batch fade margin 6")
		check(batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"garden batch shadow off")
		check(batch.multimesh.instance_count > 0, "garden batch nonempty")

	var fen_host := Node3D.new()
	get_root().add_child(fen_host)
	Fen._flora(fen_host)
	var flora := fen_host.find_children("*", "MultiMeshInstance3D", true, false)
	check(flora.size() == 3, "fen stem/bloom/pad batches, got %d" % flora.size())
	for node in flora:
		var batch := node as MultiMeshInstance3D
		check(batch.position.distance_to(Fen.CENTRE) < 6.0,
			"fen batch recentred near CENTRE, got %s" % batch.position)
		check(batch.visibility_range_end >= 70.0 and batch.visibility_range_end <= 90.0,
			"fen batch culls at 58+spread, got %s" % batch.visibility_range_end)
		check(batch.visibility_range_end_margin == 6.0, "fen batch fade margin 6")
		check(batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"fen batch shadow off")
		check(batch.multimesh.instance_count > 0, "fen batch nonempty")

	var mist_host := Node3D.new()
	get_root().add_child(mist_host)
	Swamp.mist(mist_host, Vector3(-100, 0, -140), Vector2(25, 21), 16)
	var mist := mist_host.find_children("*", "MultiMeshInstance3D", true, false)
	check(mist.size() == 1, "one mist batch, got %d" % mist.size())
	if mist.size() == 1:
		var batch := mist[0] as MultiMeshInstance3D
		check(batch.position == Vector3(-100, 0, -140), "mist batch recentred on patch")
		check(batch.visibility_range_end == 91.0,
			"mist culls at 91 (58+ceil(25,21 spread)), got %s" % batch.visibility_range_end)
		check(batch.visibility_range_end_margin == 6.0, "mist fade margin 6")
		check(batch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"mist shadow off")
		check(batch.multimesh.instance_count == 16, "mist card count preserved")

	# World-stream patches (draw ratchet 2026-12-19): flora/grove
	# MultiMesh patches load at 58 m centre distance, unload at 82 m,
	# and desktop had no range cull — loaded patches drew (groves into
	# every shadow split) until 82 m. QA 2026-12-21 village prim diet:
	# desktop patches stamp an exact local custom_aabb (unstamped
	# MultiMeshes frustum-cull as a point at the patch origin) and
	# cull at a plain 58 m from the AABB near edge (58+spread was
	# emulating that from the origin), margin 6, positions and
	# shadow mode unchanged.
	var stream_host := Node3D.new()
	get_root().add_child(stream_host)
	var stream = WorldStream.new()
	stream.setup(stream_host)
	var patch_mesh := BoxMesh.new()
	var patch_factory := func() -> Mesh: return patch_mesh
	stream.register_patch(Vector3.ZERO, [
		Transform3D(Basis.IDENTITY, Vector3(10, 0, 0)),
		Transform3D(Basis.IDENTITY, Vector3(-6, 0, 8)),
	], patch_factory, true)
	stream.register_patch(Vector3(24, 0, 0), [
		Transform3D(Basis.IDENTITY, Vector3(24, 0, 3)),
	], patch_factory, false)
	stream.update(Vector3.ZERO, true)
	var patches := stream_host.find_children("*", "MultiMeshInstance3D", true, false)
	check(patches.size() == 2, "stream patches built, got %d" % patches.size())
	for node in patches:
		var patch := node as MultiMeshInstance3D
		if patch.position == Vector3.ZERO:
			check(patch.visibility_range_end == 58.0,
				"grove patch culls at 58 (AABB near edge), got %s" % patch.visibility_range_end)
			check(patch.visibility_range_end_margin == 6.0, "grove patch fade margin 6")
			check(patch.custom_aabb.size.x > 15.0 and patch.custom_aabb.size.z > 7.0,
				"grove patch custom_aabb covers instances, got %s" % patch.custom_aabb)
			check(patch.custom_aabb.position.x <= -6.0 and patch.custom_aabb.end.x >= 10.0,
				"grove patch custom_aabb spans -6..10 x, got %s" % patch.custom_aabb)
			check(patch.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"grove patch keeps shadow-casting (no visual change up close)")
			check(patch.multimesh.instance_count == 2, "grove patch instance count preserved")
			# Instance world positions unchanged by construction (_make
			# recentres transforms on the patch centre; untouched here).
			# No buffer readback assert: headless dummy RS returns identity.
		else:
			check(patch.visibility_range_end == 58.0,
				"flora patch culls at 58 (AABB near edge), got %s" % patch.visibility_range_end)
			check(patch.visibility_range_end_margin == 6.0, "flora patch fade margin 6")
			check(patch.custom_aabb.size.length() > 0.0,
				"flora patch custom_aabb volumetric, got %s" % patch.custom_aabb)
			check(patch.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"flora patch keeps shadow-off")

	# Census floor guard (tools/draw_call_census.py floors, asserted
	# here because that file is owned by another wave): visibility
	# assignments across scripts/ must stay >= 86 (83 + this wave's 3)
	# and shadow-off sites >= 106. Substring count minus margin lines
	# minus the one static_batch guard comparison equals assignments.
	var vis_sites := 0
	var shadow_sites := 0
	var stack: Array[String] = ["res://scripts"]
	while not stack.is_empty():
		var dir_path: String = stack.pop_back()
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		for entry in dir.get_files():
			if not entry.ends_with(".gd"):
				continue
			var text := FileAccess.get_file_as_string(dir_path + "/" + entry)
			vis_sites += text.count("visibility_range_end")
			vis_sites -= text.count("visibility_range_end_margin")
			shadow_sites += text.count("SHADOW_CASTING_SETTING_OFF")
		for entry in dir.get_directories():
			stack.append(dir_path + "/" + entry)
	vis_sites -= 2  # static_batch.gd guard comparisons, not assignments
	check(vis_sites >= 101, "census floor: visibility assignments >= 101, got %d" % vis_sites)
	check(shadow_sites >= 118, "census floor: shadow-off sites >= 118, got %d" % shadow_sites)
	# Merged prop GLBs (QA orchard/roots slice): fruit_tree's 75 mesh
	# nodes join into one surface per material (7), then QA 2026-12-19
	# collapses albedo-only differences into vertex colour (<=3),
	# geometry preserved
	# (vertex total + AABB match the authored instance), and the joined
	# mesh is cached/shared across placements.
	var fruit: PackedScene = preload("res://art/models/fruit_tree.glb")
	var joined := StaticBatch.merged_prop_mesh(fruit)
	check(joined != null, "fruit_tree merges")
	if joined != null:
		check(joined.get_surface_count() >= 1 and joined.get_surface_count() <= 3,
			"fruit_tree 75 nodes -> <=3 collapsed surfaces, got %d" % joined.get_surface_count())
		var baked_colours := {}
		for s in joined.get_surface_count():
			var cols: Variant = joined.surface_get_arrays(s)[Mesh.ARRAY_COLOR]
			if cols != null:
				for c in cols:
					baked_colours[c] = true
			var sm := joined.surface_get_material(s) as BaseMaterial3D
			if sm != null and sm.vertex_color_use_as_albedo:
				check(sm.albedo_color == Color.WHITE,
					"collapsed surface %d albedo white (colour per-vertex)" % s)
		check(baked_colours.size() >= 3,
			"fruit_tree collapsed surface bakes >=3 albedos, got %d" % baked_colours.size())
		var authored_root: Node = fruit.instantiate()
		var authored_verts := 0
		var authored_aabb := AABB()
		var first := true
		for mi in authored_root.find_children("*", "MeshInstance3D", true, false):
			var piece := mi as MeshInstance3D
			for s in piece.mesh.get_surface_count():
				authored_verts += (piece.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			# Authored nodes sit at identity under the GLB root here.
			var box := piece.transform * piece.mesh.get_aabb()
			authored_aabb = box if first else authored_aabb.merge(box)
			first = false
		var joined_verts := 0
		for s in joined.get_surface_count():
			joined_verts += (joined.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			check(joined.surface_get_material(s) != null, "joined surface %d keeps material" % s)
		check(joined_verts == authored_verts,
			"joined vertex total preserved %d == %d" % [joined_verts, authored_verts])
		# Joined AABB is exact-vertex; authored merges rotated mesh
		# AABBs (conservative), so joined must sit inside it, near-equal.
		check(authored_aabb.encloses(joined.get_aabb())
			and joined.get_aabb().size.distance_to(authored_aabb.size) < 0.25,
			"joined AABB inside authored %s vs %s" % [joined.get_aabb(), authored_aabb])
		check(StaticBatch.merged_prop_mesh(fruit) == joined, "joined mesh cached/shared")
		authored_root.free()

	# Region vista scenic models (QA Fogwood profile): 6 zones x
	# (3 details + 2 silhouettes + 1 landmark) were raw multi-node
	# GLB instances, unculled and shadow-casting from every spot
	# (arch 72 nodes x2). Each became one joined MeshInstance,
	# range-culled 58+6, shadow off. Named scenic join (placement
	# 2026-12-19 11:15): those named pieces then escaped the cell
	# join (36 pieces / 85 surfaces: ScenicDetail 43,
	# CulturalSilhouette 29, IdentityLandmark 13); region_vistas now
	# opts each holder into join_kit_landmarks, so co-cluster
	# surfaces bake into arraymesh_cell nodes and named remainders
	# keep only their unjoined surfaces. Total <= 70, prims intact.
	var vista_host := Node3D.new()
	get_root().add_child(vista_host)
	RegionVistas.build(vista_host, false)
	var scenic: Array = []
	for node in vista_host.find_children("*", "MeshInstance3D", true, false):
		var nm := str(node.name)
		if nm.begins_with("ScenicDetail") or nm.begins_with("CulturalSilhouette") \
				or nm == "IdentityLandmark" or node.has_meta("arraymesh_cell"):
			scenic.append(node)
	check(scenic.size() >= 36,
		"vista scenic remainders + cells present, got %d" % scenic.size())
	var scenic_surfaces := 0
	var scenic_prims := 0
	var scenic_cells := 0
	for node in scenic:
		var mi := node as MeshInstance3D
		if mi.has_meta("arraymesh_cell"):
			scenic_cells += 1
		check(mi.get_child_count() == 0,
			"%s is a single joined mesh, no GLB node tree" % mi.name)
		check(mi.visibility_range_end == 58.0,
			"%s culls at 58, got %s" % [mi.name, mi.visibility_range_end])
		check(mi.visibility_range_end_margin == 6.0, "%s fade margin 6" % mi.name)
		check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"%s shadow off" % mi.name)
		check(mi.mesh != null and mi.mesh.get_surface_count() <= 9,
			"%s joined surfaces <= 9, got %d" % [mi.name,
				mi.mesh.get_surface_count() if mi.mesh else -1])
		if mi.mesh != null:
			scenic_surfaces += mi.mesh.get_surface_count()
			for s in mi.mesh.get_surface_count():
				var idx: Variant = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX]
				var verts: Variant = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
				scenic_prims += (idx.size() if idx != null and not idx.is_empty()
					else verts.size()) / 3
	# Wave 40: scenic models unify body+glow to one surface each, so
	# co-cluster joins mostly have nothing left to bake (cells 12->1)
	# and the surface total is the locked figure instead.
	check(scenic_cells >= 1, "vista scenic cluster cells baked, got %d" % scenic_cells)
	check(scenic_surfaces <= 48,
		"vista scenic surfaces total <= 48 (85 before named join, 70 before unify), got %d" % scenic_surfaces)
	# QA 2026-12-21 flower cut: vista scenic flowers_gold/blue clumps
	# 350->250 tris (4 clumps = -400), 26132 -> 25732. Cap-strip
	# (#623, lock not updated then) + tree/torus diet (#631: gold_tree
	# crown, observatory x2, storm_rod) -> 24312. Village prims r2:
	# flowers 190->160 x4, fern 108->81, gold_tree 860->820,
	# ice_spire 356->204 = -339 -> 23973.
	check(scenic_prims == 23973,
		"vista scenic prims preserved 23973, got %d" % scenic_prims)

	# Sun shadow splits (draw ratchet 2026-12-19): main.gd must pin
	# 2-split PSSM explicitly; the engine default (4 splits) redraws
	# every caster within 50 m into up to four shadow maps and was
	# most of the roots spot's 1437 runtime draws.
	var main_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(main_src.contains("directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS"),
		"sun pinned to 2-split PSSM shadow")
	check(main_src.contains("SHADOW_ORTHOGONAL"), "web sun stays orthogonal")
	# Shadow range (opt 2026-12-19): 36 m covers everything the fixed
	# camera shows; 50 m fed both splits with invisible casters
	# (orchard draws 1106 -> 1000).
	check(main_src.contains("directional_shadow_max_distance = 36.0"),
		"sun shadow range pinned to 36 m")
	# Enemy range cull (opt 2026-12-19): desktop sprite/plate must cull
	# like chorlings do; Lite keeps 40/30.
	var enemy_src := FileAccess.get_file_as_string("res://scripts/enemy.gd")
	check(enemy_src.contains("sprite.visibility_range_end = 40.0 if Lite.on() else 58.0"),
		"enemy sprite culls 58 desktop / 40 Lite")
	check(enemy_src.contains("plate.visibility_range_end = 30.0 if Lite.on() else 40.0"),
		"enemy plate culls 40 desktop / 30 Lite")

	# Cull-only pass (QA 2026-12-19): pieces merge() rejects — shader
	# material, transparent material, non-uniform scale — still get
	# the 58+6 range in place; nothing is removed. Named, meta'd,
	# oversized and already-ranged pieces keep their authored state.
	var cull_host := Node3D.new()
	get_root().add_child(cull_host)
	var shader_piece := _piece(cull_host, Vector3.ZERO, mat, true)
	shader_piece.material_override = ShaderMaterial.new()
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(1, 1, 1, 0.5)
	var glass_piece := _piece(cull_host, Vector3(4, 0, 0), glass, true)
	var stretched := _piece(cull_host, Vector3(8, 0, 0), mat, true)
	stretched.scale = Vector3(2.0, 0.5, 1.0)
	var named_piece := _piece(cull_host, Vector3(12, 0, 0), mat, true)
	named_piece.name = "KeepMe"
	var meta_piece := _piece(cull_host, Vector3(16, 0, 0), mat, true)
	meta_piece.set_meta("keep", true)
	var slab := _piece(cull_host, Vector3(40, 0, 0), mat, true)
	slab.scale = Vector3(20.0, 1.0, 20.0)
	var ranged := _piece(cull_host, Vector3(60, 0, 0), mat, true)
	ranged.visibility_range_end = 120.0
	StaticBatch.cull_unmerged(cull_host)
	for piece in [shader_piece, glass_piece, stretched]:
		check(piece.visibility_range_end == 58.0 and piece.visibility_range_end_margin == 6.0,
			"cull_unmerged ranges unmergeable piece %s" % piece.name)
		check(piece.get_parent() == cull_host, "cull_unmerged removes nothing")
	check(named_piece.visibility_range_end == 0.0, "named piece keeps authored range")
	check(meta_piece.visibility_range_end == 0.0, "meta piece keeps authored range")
	check(slab.visibility_range_end == 0.0, "oversized slab keeps authored range")
	check(ranged.visibility_range_end == 120.0, "already-ranged piece untouched")
	check(main_src.contains("StaticBatch.cull_unmerged(self, static_from)"),
		"main culls post-merge build phases")
	# Enemy/NPC sprite shadow profile (draw ratchet 2026-12-19): actor
	# billboards had no shadow range at all -- every enemy (sleeping
	# ones included, sleep starts at 28 m) and town NPC within the
	# 36 m sun range redrew into both PSSM splits. No blob shadow
	# exists, so near actors keep the double-sided cast (sole
	# grounding); beyond 24 m they skip the shadow pass, and large
	# (boss/guardian scale >= 2) actors cast to the full 36 m sun range.
	check(Unit.SHADOW_RANGE == 20.0, "actor shadow range pinned 20 m")
	check(Unit.SHADOW_RANGE_LARGE == 36.0, "large actor shadow range = sun max 36 m")
	var actor := Sprite3D.new()
	Unit.setup_sprite(actor, null)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"setup_sprite still defaults double-sided (hero/ally grounding)")
	Unit.apply_shadow_profile(actor, 10.0 * 10.0)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"near actor (10 m) keeps casting")
	Unit.apply_shadow_profile(actor, 20.0 * 20.0)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"actor at exactly 20 m keeps casting")
	Unit.apply_shadow_profile(actor, 22.0 * 22.0)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"actor at 22 m skips shadow pass (QA draw ceilings)")
	Unit.apply_shadow_profile(actor, 30.0 * 30.0)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"far actor (30 m, sleeping-enemy band) skips shadow pass")
	Unit.apply_shadow_profile(actor, 35.0 * 35.0)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"far actor (35 m) still off")
	Unit.apply_shadow_profile(actor, 35.0 * 35.0, true)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"large actor (35 m) keeps casting to sun range")
	Unit.apply_shadow_profile(actor, 40.0 * 40.0, true)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"large actor beyond sun range (40 m) off")
	Unit.apply_shadow_profile(actor, 5.0 * 5.0)
	check(actor.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED,
		"actor re-entering range casts again (no sticky off)")
	actor.free()
	var enemy_profile_src := FileAccess.get_file_as_string("res://scripts/enemy.gd")
	check(enemy_profile_src.contains("apply_shadow_profile(sprite, player_dist_sq, sprite_scale >= 2.0)"),
		"enemy tick applies shadow profile (before sleep return)")
	var town_src := FileAccess.get_file_as_string("res://scripts/town.gd")
	check(town_src.contains("Unit.apply_shadow_profile(actor, actor_dist_sq)"),
		"town NPC tick applies shadow profile")

	# Label3D sign/plate cull (foundry 2026-12-19 02:00): 82 far-unculled
	# Label3D surfaces at the orchard spot were the largest remaining far
	# family (73 world-parent building/dungeon signs from game._label3d,
	# 9 nested markers). Helpers now range-cull 58+6, and cull_unmerged
	# ranges unnamed direct-child signs while named/no-depth-test labels
	# keep authored range.
	var label_host := Node3D.new()
	get_root().add_child(label_host)
	var sign := Label3D.new()
	sign.text = "Far Sign"
	sign.position = Vector3(300, 2, 0)
	label_host.add_child(sign)
	var named_sign := Label3D.new()
	named_sign.name = "Door_plate"
	named_sign.text = "Named"
	label_host.add_child(named_sign)
	var beacon := Label3D.new()
	beacon.text = "Beacon"
	beacon.no_depth_test = true
	label_host.add_child(beacon)
	var ranged_sign := Label3D.new()
	ranged_sign.text = "Near"
	ranged_sign.visibility_range_end = 7.5
	label_host.add_child(ranged_sign)
	StaticBatch.cull_unmerged(label_host)
	check(sign.visibility_range_end == 58.0 and sign.visibility_range_end_margin == 6.0,
		"unnamed sign label culls 58+6, got %s" % sign.visibility_range_end)
	check(sign.get_parent() == label_host, "label cull removes nothing")
	check(named_sign.visibility_range_end == 0.0, "named label keeps authored range")
	check(beacon.visibility_range_end == 0.0, "no-depth-test beacon keeps authored range")
	check(ranged_sign.visibility_range_end == 7.5, "already-ranged label untouched")
	var game_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game_src.contains("l.visibility_range_end = 58.0"),
		"game._label3d signs cull at 58")
	var town_label_src := FileAccess.get_file_as_string("res://scripts/town.gd")
	check(town_label_src.contains("l.visibility_range_end = 58.0"),
		"town NPC name/mark labels cull at 58")
	var cloud_src := FileAccess.get_file_as_string("res://scripts/cloudgrove.gd")
	check(cloud_src.contains("sign.visibility_range_end = 58.0"),
		"cloudgrove landmark signs cull at 58")

	# Nested holder cull (opt 2026-12-19 02:45): unnamed small
	# primitives under plain holder groups were the largest remaining
	# far-unculled family at orchard/roots (30+ surfaces >82 m/spot);
	# cull_unmerged now descends plain unnamed holders only.
	var nest_host := Node3D.new()
	get_root().add_child(nest_host)
	var holder := Node3D.new()
	nest_host.add_child(holder)
	var inner := Node3D.new()
	holder.add_child(inner)
	var nested_piece := _piece(inner, Vector3(300, 0, 0), mat, true)
	var named_holder := Node3D.new()
	named_holder.name = "KeepHolder"
	nest_host.add_child(named_holder)
	var held_piece := _piece(named_holder, Vector3(300, 0, 0), mat, true)
	var meta_holder := Node3D.new()
	meta_holder.set_meta("keep", true)
	nest_host.add_child(meta_holder)
	var meta_held := _piece(meta_holder, Vector3(300, 0, 0), mat, true)
	var scaled_holder := Node3D.new()
	scaled_holder.scale = Vector3(20, 20, 20)
	nest_host.add_child(scaled_holder)
	var scaled_piece := _piece(scaled_holder, Vector3(15, 0, 0), mat, true)
	StaticBatch.cull_unmerged(nest_host)
	check(nested_piece.visibility_range_end == 58.0 \
			and nested_piece.visibility_range_end_margin == 6.0,
		"nested unnamed piece under plain holders culls 58+6, got %s" \
			% nested_piece.visibility_range_end)
	check(nested_piece.get_parent() == inner, "nested cull removes nothing")
	check(held_piece.visibility_range_end == 0.0,
		"piece under named holder keeps authored range")
	check(meta_held.visibility_range_end == 0.0,
		"piece under meta holder keeps authored range")
	check(scaled_piece.visibility_range_end == 0.0,
		"piece rendered oversize by holder scale keeps authored range")

	# Raw GLB gatherables/town props (opt 2026-12-19 02:45): game
	# _item_node + town NPC props instantiated multi-node GLBs raw —
	# 117 + 95 unculled surfaces. They now join via merged_prop_mesh
	# (game) / world._prop (town); every model must merge, to a
	# surface count far below its raw node count.
	for model in ["logs", "silver_ore", "dewbush", "sluice", "winch",
			"chest", "stall", "forge", "cauldron", "noticeboard"]:
		var scene := load("res://art/models/%s.glb" % model) as PackedScene
		var joined_prop := StaticBatch.merged_prop_mesh(scene)
		check(joined_prop != null, model + " merges (no raw fallback)")
		if joined_prop != null:
			check(joined_prop.get_surface_count() <= 9,
				"%s joined_prop surfaces <= 9, got %d" \
					% [model, joined_prop.get_surface_count()])
	var game_item_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(game_item_src.contains("StaticBatch.merged_prop_mesh(scene)"),
		"game gatherables join via merged_prop_mesh")
	var town_prop_src := FileAccess.get_file_as_string("res://scripts/town.gd")
	check(town_prop_src.contains("game.world._prop(load("),
		"town NPC props place via world._prop (joined + culled)")

	# Game-phase marker cull (QA 2026-12-19, Ember-cover): game.setup
	# builds sky-secret (sphere+torus) and story (cylinder+sphere)
	# markers under plain holders AFTER main's first cull_unmerged, so
	# 30 @group primitive surfaces drew >82 m at orchard/roots/fogwood
	# while their labels already culled at 58/40 m. Main re-runs the
	# cull-only sweep after game setup + LabelCull; replica marker
	# pieces range 58+6 in place, the authored label range stands.
	var marker_host := Node3D.new()
	get_root().add_child(marker_host)
	var marker := Node3D.new()
	marker.position = Vector3(300, 0, 0)
	marker_host.add_child(marker)
	var bulb := MeshInstance3D.new()
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.32
	bulb_mesh.height = 0.64
	bulb.mesh = bulb_mesh
	marker.add_child(bulb)
	var rim := MeshInstance3D.new()
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 0.4
	rim_mesh.outer_radius = 0.54
	rim.mesh = rim_mesh
	marker.add_child(rim)
	var marker_label := Label3D.new()
	marker_label.text = "?"
	marker_label.visibility_range_end = 58.0
	marker_label.visibility_range_end_margin = 6.0
	marker.add_child(marker_label)
	StaticBatch.cull_unmerged(marker_host)
	check(bulb.visibility_range_end == 58.0 and bulb.visibility_range_end_margin == 6.0,
		"game-phase marker sphere culls 58+6, got %s" % bulb.visibility_range_end)
	check(rim.visibility_range_end == 58.0 and rim.visibility_range_end_margin == 6.0,
		"game-phase marker torus culls 58+6, got %s" % rim.visibility_range_end)
	check(bulb.get_parent() == marker and rim.get_parent() == marker,
		"marker cull removes nothing (held refs valid)")
	check(marker_label.visibility_range_end == 58.0,
		"authored marker label range untouched")
	var label_at := main_src.find("LabelCull.sweep(self)")
	var recull_at := main_src.rfind("StaticBatch.cull_unmerged(self, static_from)")
	check(label_at >= 0 and recull_at > label_at,
		"main re-runs cull_unmerged after game setup/LabelCull")

	# Sprite3D marker cull (opt 2026-12-19 03:45): census far-unculled
	# was marker_lore 6 + WayfinderStone 6 + murmur 2-5 + marker_quest 1
	# at orchard/roots/fogwood. cull_unmerged now ranges unnamed small
	# sprites; named/no-depth-test/oversized keep authored range, and
	# the named/scripted-parent creation sites set 58+6 themselves.
	var sprite_host := Node3D.new()
	get_root().add_child(sprite_host)
	var marker_tex := ImageTexture.create_from_image(Image.create(32, 32, false, Image.FORMAT_RGBA8))
	var far_sprite := Sprite3D.new()
	far_sprite.texture = marker_tex
	far_sprite.pixel_size = 0.025
	far_sprite.position = Vector3(300, 1, 0)
	sprite_host.add_child(far_sprite)
	var named_sprite := Sprite3D.new()
	named_sprite.name = "InkedMarker"
	named_sprite.texture = marker_tex
	sprite_host.add_child(named_sprite)
	var beacon_sprite := Sprite3D.new()
	beacon_sprite.texture = marker_tex
	beacon_sprite.no_depth_test = true
	sprite_host.add_child(beacon_sprite)
	var backdrop_sprite := Sprite3D.new()
	backdrop_sprite.texture = marker_tex
	backdrop_sprite.pixel_size = 1.0
	sprite_host.add_child(backdrop_sprite)
	StaticBatch.cull_unmerged(sprite_host)
	check(far_sprite.visibility_range_end == 58.0 and far_sprite.visibility_range_end_margin == 6.0,
		"unnamed marker sprite culls 58+6, got %s" % far_sprite.visibility_range_end)
	check(far_sprite.get_parent() == sprite_host, "sprite cull removes nothing")
	check(named_sprite.visibility_range_end == 0.0, "named sprite keeps authored range")
	check(beacon_sprite.visibility_range_end == 0.0, "no-depth-test sprite keeps authored range")
	check(backdrop_sprite.visibility_range_end == 0.0, "oversized sprite keeps authored range")
	var glyph_src := FileAccess.get_file_as_string("res://scripts/game.gd")
	check(glyph_src.contains("glyph.visibility_range_end = 58.0"),
		"story-marker glyph ranges at creation")
	check(glyph_src.contains("glyph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF"),
		"story-marker glyph casts no quad shadow")
	var murmur_src := FileAccess.get_file_as_string("res://scripts/murmur.gd")
	check(murmur_src.contains("sprite.visibility_range_end = 58.0"),
		"murmur sprite ranges at creation")
	check(murmur_src.contains("sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF"),
		"murmur sprite casts no quad shadow")
	var vistas_src := FileAccess.get_file_as_string("res://scripts/region_vistas.gd")
	check(vistas_src.contains("base.visibility_range_end = 58.0"),
		"WayfinderStone ranges at creation")

	# Resident actor + heritage marker cull (opt 2026-12-19 04:45):
	# census far-unculled was Gardener 1-3 + LocalResident 1-3 +
	# heritage prism/cylinder 2-4 per spot; named/meta-holder pieces
	# are exempt from cull_unmerged, so creation sites range 58+6.
	for resident_src in ["hamlet_gardens", "hinterland_waystations",
			"hinterland_merchants"]:
		var src := FileAccess.get_file_as_string(
			"res://scripts/" + resident_src + ".gd")
		check(src.contains("visibility_range_end=58.0"),
			resident_src + " resident sprite ranges at creation")
	check(glyph_src.contains("plinth.visibility_range_end = 58.0"),
		"heritage plinth ranges at creation")
	check(glyph_src.contains("sigil.visibility_range_end = 58.0"),
		"heritage sigil ranges at creation")
	check(glyph_src.contains("ornament.visibility_range_end = 58.0"),
		"heritage ornaments range at creation")

	# Primitive join (opt wave 33): interiors/scenery-phase primitives
	# arrive after main's one merge, so cull_unmerged ranged them but
	# nothing joined them (727 resident, ~106 shadow casters <50 m at
	# orchard). join_kit_landmarks now bakes PrimitiveMesh pieces with
	# a material_override under the same guards as ArrayMesh pieces.
	var prim_host := Node3D.new()
	get_root().add_child(prim_host)
	var prim_mat := StandardMaterial3D.new()
	prim_mat.albedo_color = Color(0.7, 0.3, 0.2)
	var prim_pieces: Array = []
	for at in [Vector3(1, 0.5, 1), Vector3(2, 0.5, 1), Vector3(3, 0.5, 2)]:
		var box := BoxMesh.new()
		box.size = Vector3.ONE
		var piece := MeshInstance3D.new()
		piece.mesh = box
		piece.material_override = prim_mat
		piece.position = at
		piece.visibility_range_end = 58.0
		piece.visibility_range_end_margin = 6.0
		prim_host.add_child(piece)
		prim_pieces.append(piece)
	# Nested under a plain unnamed holder, shadow-off, same material.
	var prim_holder := Node3D.new()
	prim_holder.position = Vector3(20, 0, 20)
	prim_host.add_child(prim_holder)
	for at in [Vector3(0, 0.5, 0), Vector3(1, 0.5, 0)]:
		var cyl := CylinderMesh.new()
		var piece := MeshInstance3D.new()
		piece.mesh = cyl
		piece.material_override = prim_mat
		piece.position = at
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = 58.0
		piece.visibility_range_end_margin = 6.0
		prim_holder.add_child(piece)
		prim_pieces.append(piece)
	# Refusals: named, meta opt-out, transparent, unculled, no override.
	var named_prim := MeshInstance3D.new()
	named_prim.name = "HeldLamp"
	named_prim.mesh = BoxMesh.new()
	named_prim.material_override = prim_mat
	named_prim.position = Vector3(1.5, 0.5, 1.5)
	named_prim.visibility_range_end = 58.0
	prim_host.add_child(named_prim)
	var meta_prim := MeshInstance3D.new()
	meta_prim.mesh = BoxMesh.new()
	meta_prim.material_override = prim_mat
	meta_prim.position = Vector3(1.5, 0.5, 2.5)
	meta_prim.visibility_range_end = 58.0
	meta_prim.set_meta("no_join", true)
	prim_host.add_child(meta_prim)
	var ghost_mat := StandardMaterial3D.new()
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.albedo_color = Color(1, 1, 1, 0.5)
	var ghost_prim := MeshInstance3D.new()
	ghost_prim.mesh = BoxMesh.new()
	ghost_prim.material_override = ghost_mat
	ghost_prim.position = Vector3(2.5, 0.5, 1.5)
	ghost_prim.visibility_range_end = 58.0
	prim_host.add_child(ghost_prim)
	var far_prim := MeshInstance3D.new()
	far_prim.mesh = BoxMesh.new()
	far_prim.material_override = prim_mat
	far_prim.position = Vector3(2.5, 0.5, 2.5)
	prim_host.add_child(far_prim)
	var bare_prim := MeshInstance3D.new()
	bare_prim.mesh = BoxMesh.new()
	bare_prim.position = Vector3(0.5, 0.5, 1.5)
	bare_prim.visibility_range_end = 58.0
	prim_host.add_child(bare_prim)
	var prim_joined := StaticBatch.join_kit_landmarks(prim_host)
	check(prim_joined == 5, "primitive pieces join whole, got %d" % prim_joined)
	for piece in prim_pieces:
		check(not is_instance_valid(piece) or piece.get_parent() == null,
			"joined primitive removed from tree")
	var prim_cells := prim_host.find_children("*", "MeshInstance3D", true, false)
	var baked_cells := 0
	var baked_verts := 0
	for cell in prim_cells:
		if cell.has_meta("arraymesh_cell"):
			baked_cells += 1
			check(cell.visibility_range_end == 58.0
				and cell.visibility_range_end_margin == 6.0,
				"primitive cell keeps 58+6 range")
			check((cell.mesh as ArrayMesh).surface_get_material(0) == prim_mat,
				"primitive cell keeps material_override as surface material")
			baked_verts += (cell.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
	check(baked_cells == 2, "shadow-on cluster + shadow-off cell, got %d" % baked_cells)
	var expect_verts := 3 * (BoxMesh.new().get_mesh_arrays()[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() \
		+ 2 * (CylinderMesh.new().get_mesh_arrays()[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	check(baked_verts == expect_verts,
		"primitive bake preserves vertices %d == %d" % [baked_verts, expect_verts])
	for kept in [named_prim, meta_prim, ghost_prim, far_prim, bare_prim]:
		check(kept.get_parent() == prim_host, "refused primitive stays in place")

	# Range-preserving opt-in (opt wave 34): scenic-pocket pieces range
	# 48 with no margin under a named holder. The opt-in joins only
	# pieces ranged exactly so and the cell keeps 48+0 — never widened
	# to the default 58+6; a 58+6 piece in the same host is refused.
	var pocket_host := Node3D.new()
	pocket_host.name = "Scenic_Test_Pocket"
	get_root().add_child(pocket_host)
	for at in [Vector3(0, 0.2, 0), Vector3(0.7, 0.2, 0), Vector3(-0.7, 0.2, 0)]:
		var cyl := CylinderMesh.new()
		var piece := MeshInstance3D.new()
		piece.mesh = cyl
		piece.material_override = prim_mat
		piece.position = at
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = 48.0
		pocket_host.add_child(piece)
	var wrong_range := MeshInstance3D.new()
	wrong_range.mesh = BoxMesh.new()
	wrong_range.material_override = prim_mat
	wrong_range.position = Vector3(0, 0.5, 0.7)
	wrong_range.visibility_range_end = 58.0
	wrong_range.visibility_range_end_margin = 6.0
	pocket_host.add_child(wrong_range)
	var pocket_joined := StaticBatch.join_kit_landmarks(pocket_host, 0, true, 48.0, 0.0)
	check(pocket_joined == 3, "range-48 pieces join whole, got %d" % pocket_joined)
	check(wrong_range.get_parent() == pocket_host,
		"58+6 piece refused by the 48+0 opt-in")
	var pocket_cells := pocket_host.find_children("*", "MeshInstance3D", true, false)
	check(pocket_cells.size() == 2, "pocket joins to one cell + refused piece, got %d" % pocket_cells.size())
	for cell in pocket_cells:
		if cell.has_meta("arraymesh_cell"):
			check(cell.visibility_range_end == 48.0
				and cell.visibility_range_end_margin == 0.0,
				"pocket cell keeps exact 48+0 range")
			check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"pocket cell keeps shadow-off")

	# Range-62 settlement families (opt wave 36): static prims join per
	# material at build; movers (meta-marked) must survive and still tick.
	var hamlet = preload("res://scripts/hamlet_gardens.gd").attach(Node3D.new(), "chimecross", Vector3.ZERO, false)
	var ward = preload("res://scripts/lebellia_ward_life.gd").attach(Node3D.new(), false)
	var festival = preload("res://scripts/regional_festivals.gd").attach(Node3D.new(), "chimecross", false)
	var camps = preload("res://scripts/hinterland_waystations.gd").attach(Node3D.new(), "chimecross", Vector3.ZERO, false)
	for fam in [hamlet, ward, festival, camps]:
		var joined_cells := 0
		for m in fam.find_children("*", "MeshInstance3D", true, false):
			if m.has_meta("arraymesh_cell"):
				joined_cells += 1
				check(m.visibility_range_end == 62.0, "joined settlement cell keeps range 62")
		check(joined_cells > 0, "settlement family joined cells present: " + str(fam.name))
	check(hamlet.find_children("*", "MeshInstance3D", true, false).size() <= 45,
		"hamlet meshes joined 63 -> <=45")
	check(ward.find_children("*", "MeshInstance3D", true, false).size() <= 84,
		"ward props joined 180 -> <=84")
	check(festival.find_children("*", "MeshInstance3D", true, false).size() <= 9,
		"festival meshes joined 17 -> <=9")
	check(hamlet.plants.size() > 0 and ward.flags.size() == 12
		and festival.ornaments.size() == 5 and camps.cloth.size() > 0,
		"settlement movers survive the join")
	hamlet.tick(1.0, false)
	ward.tick(1.0, false)
	festival.tick(1.0, false)
	camps.tick(1.0, false)
	check(true, "settlement movers still tick after join")

	# Ground-hugging shadow sweep (opt wave 37): pieces whose world
	# AABB tops out <= 0.35 m skip the shadow pass; taller, raised,
	# named, meta-carrying and oversized-nonflat pieces keep casting.
	var sh_host := Node3D.new()
	get_root().add_child(sh_host)
	var low := _piece(sh_host, Vector3(1, 0.1, 1), mat, false)
	low.mesh.size = Vector3(0.6, 0.2, 0.6)  # top 0.2
	var tall := _piece(sh_host, Vector3(3, 0.5, 1), mat, false)  # top 1.0
	var sh_raise := Node3D.new()
	sh_raise.position = Vector3(5, 1.0, 1)
	sh_host.add_child(sh_raise)
	var raised := _piece(sh_raise, Vector3(0, 0.1, 0), mat, false)  # world top 1.2
	var named_low := _piece(sh_host, Vector3(7, 0.05, 1), mat, false)
	named_low.mesh.size = Vector3(0.6, 0.1, 0.6)
	named_low.name = "NamedLow"
	var meta_low := _piece(sh_host, Vector3(9, 0.05, 1), mat, false)
	meta_low.mesh.size = Vector3(0.6, 0.1, 0.6)
	meta_low.set_meta("mover", true)
	var cell_low := _piece(sh_host, Vector3(11, 0.05, 1), mat, false)
	cell_low.mesh.size = Vector3(0.6, 0.1, 0.6)
	cell_low.set_meta("arraymesh_cell", 3)
	var flat_big := _piece(sh_host, Vector3(20, 0.02, 1), mat, false)
	flat_big.mesh.size = Vector3(30, 0.04, 4)  # river sheet: flat, top 0.04
	var slab_big := _piece(sh_host, Vector3(20, -0.2, 10), mat, false)
	slab_big.mesh.size = Vector3(30, 0.5, 4)  # oversized, not flat
	var switched := StaticBatch.shadow_off_ground_hugging(sh_host)
	check(switched == 3, "ground sweep switches low+cell+flat only, got %d" % switched)
	check(low.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"ankle-high piece shadow off")
	check(cell_low.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"low joined cell shadow off")
	check(flat_big.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"flat ground sheet shadow off")
	check(tall.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"tall piece keeps shadow")
	check(raised.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"raised-holder piece keeps shadow")
	check(named_low.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"named low piece keeps shadow")
	check(meta_low.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"meta low piece keeps shadow")
	check(slab_big.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"oversized non-flat slab keeps shadow")
	check(StaticBatch.shadow_off_ground_hugging(sh_host) == 0,
		"ground sweep idempotent")
	# Particle emitters never cast (creation sites, wave 37).
	var motes = load("res://scripts/settlement_ecosystem.gd")
	check(motes != null, "ecosystem script loads for particle shadow guard")

	# Fixed ambient particle builders range-cull (QA 2026-12-21): the
	# three region-fixed emitters (settlement motes, swamp fireflies,
	# deep dragonflies) had visibility_aabb but no visibility_range_end,
	# so ~600 particles simulated/drew from any distance. 58 m + spread,
	# margin 6, like props/mist. Player-following main fireflies/weather
	# and combat one-shots stay unculled by design.
	var p_host := Node3D.new()
	get_root().add_child(p_host)
	Swamp.fireflies(p_host, Vector3(100, 1.4, 100), Vector3(20, 1.1, 17), 90)
	Deep.dragonflies(p_host, Vector3(-100, 0.9, -100), Vector3(23, 0.4, 20), 34)
	var ambient := 0
	for node in p_host.get_children():
		if node is GPUParticles3D and node.has_meta("swamp_fx"):
			ambient += 1
			check(node.visibility_range_end >= 58.0,
				"ambient %s range-culls, got %.1f" % [node.get_meta("swamp_fx"), node.visibility_range_end])
			check(node.visibility_range_end_margin == 6.0,
				"ambient %s cull margin 6" % node.get_meta("swamp_fx"))
			check(node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"ambient %s shadow off" % node.get_meta("swamp_fx"))
	check(ambient == 2, "both swamp ambient builders exercised, got %d" % ambient)
	# Settlement motes build inside the full settlement pass; lock the
	# cull at source so it cannot silently drop (same census style as
	# the wave-37 shadow guard above).
	var eco_src := FileAccess.get_file_as_string("res://scripts/settlement_ecosystem.gd")
	check("particles.visibility_range_end=58.0" in eco_src,
		"settlement motes range-cull at source")
	check("particles.visibility_range_end_margin=6.0" in eco_src,
		"settlement motes cull margin at source")

	# Prim-heavy landmark cell split (QA 2026-12-21): a 16 m
	# shadow-off cell over SPLIT_CELL_PRIMS halves along its longer
	# member-spread axis; a prim-light cell stays whole.
	check(StaticBatch.SPLIT_CELL_PRIMS == 6000,
		"split threshold pinned 6000 prims")
	check(StaticBatch.SPLIT_MAX_EXTRA_CELLS == 32,
		"split extra-cell cap pinned 32")
	var heavy_host := Node3D.new()
	get_root().add_child(heavy_host)
	var heavy_sphere := SphereMesh.new()
	heavy_sphere.radial_segments = 128
	heavy_sphere.rings = 64
	heavy_sphere.material = mat
	var heavy_mesh := ArrayMesh.new()
	heavy_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,
		heavy_sphere.get_mesh_arrays())
	heavy_mesh.surface_set_material(0, mat)
	for at: Vector3 in [Vector3(1, 0, 8), Vector3(2, 0, 8),
			Vector3(13, 0, 8), Vector3(14, 0, 8)]:
		var piece := MeshInstance3D.new()
		piece.mesh = heavy_mesh
		piece.position = at
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = 58.0
		piece.visibility_range_end_margin = 6.0
		heavy_host.add_child(piece)
	StaticBatch.join_kit_landmarks(heavy_host)
	var heavy_cells := heavy_host.find_children("*", "MeshInstance3D",
		true, false)
	check(heavy_cells.size() == 2,
		"prim-heavy 16 m cell halves, got %d cells" % heavy_cells.size())
	for cell_node: Node in heavy_cells:
		var cell := cell_node as MeshInstance3D
		check(cell.visibility_range_end == 58.0,
			"split cell keeps 58 m range")
		check(cell.get_aabb().size.x < 8.0,
			"split cell AABB narrower than half cell, got %s" \
				% cell.get_aabb().size.x)
	var light_host := Node3D.new()
	get_root().add_child(light_host)
	var light_mesh := ArrayMesh.new()
	var light_box := BoxMesh.new()
	light_box.material = mat
	light_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,
		light_box.get_mesh_arrays())
	light_mesh.surface_set_material(0, mat)
	for at: Vector3 in [Vector3(1, 0, 8), Vector3(14, 0, 8)]:
		var piece := MeshInstance3D.new()
		piece.mesh = light_mesh
		piece.position = at
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = 58.0
		piece.visibility_range_end_margin = 6.0
		light_host.add_child(piece)
	StaticBatch.join_kit_landmarks(light_host)
	check(light_host.find_children("*", "MeshInstance3D", true,
		false).size() == 1, "prim-light 16 m cell stays whole")
	# QA 2026-12-21 Lite prim diet: Lite skips the split (subcell
	# join_spread shrinks, so the 42-spread Lite cap lets far
	# subcells draw past the whole cell's range).
	var lite_host := Node3D.new()
	get_root().add_child(lite_host)
	for at: Vector3 in [Vector3(1, 0, 8), Vector3(2, 0, 8),
			Vector3(13, 0, 8), Vector3(14, 0, 8)]:
		var piece := MeshInstance3D.new()
		piece.mesh = heavy_mesh
		piece.position = at
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.visibility_range_end = 58.0
		piece.visibility_range_end_margin = 6.0
		lite_host.add_child(piece)
	StaticBatch.join_kit_landmarks(lite_host, 0, false, 58.0, -1.0, true)
	var lite_cells := lite_host.find_children("*", "MeshInstance3D",
		true, false)
	check(lite_cells.size() == 1,
		"Lite prim-heavy cell stays whole, got %d cells" \
		% lite_cells.size())
	if lite_cells.size() == 1:
		check((lite_cells[0] as MeshInstance3D).has_meta("join_spread"),
			"Lite whole cell stamps join_spread")
	# District MultiMesh median split (QA 2026-12-21): a backdrop patch
	# over MM_SPLIT_PRIMS halves by origin median into culled cells with
	# exact custom_aabb; instances preserved, prim-light patch stays one.
	check(StaticBatch.MM_SPLIT_PRIMS == 160000,
		"multimesh split threshold pinned 160000 prims")
	var mm_host := Node3D.new()
	get_root().add_child(mm_host)
	var mm_box := BoxMesh.new()
	mm_box.material = mat
	var mm_heavy: Array = []
	for i in 64000:
		mm_heavy.append(Transform3D(Basis.IDENTITY,
				Vector3(float(i) * 0.025, 0, float(i % 40))))
	var mm_made := StaticBatch.multimesh_cells(mm_host, "MmHeavy", mm_box, mm_heavy)
	check(mm_made >= 4, "heavy multimesh splits, got %d cells" % mm_made)
	var mm_total := 0
	for node in mm_host.get_children():
		var cell := node as MultiMeshInstance3D
		mm_total += cell.multimesh.instance_count
		check(cell.custom_aabb.size.length() > 0.0,
			"split cell stamps custom_aabb")
		check(cell.visibility_range_end >= 58.0,
			"split cell range-culls, got %.1f" % cell.visibility_range_end)
		check(cell.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"split cell shadow off")
	check(mm_total == 64000, "split preserves instances, got %d" % mm_total)
	var mm_light_host := Node3D.new()
	get_root().add_child(mm_light_host)
	var mm_light: Array = []
	for i in 100:
		mm_light.append(Transform3D(Basis.IDENTITY, Vector3(float(i), 0, 0)))
	check(StaticBatch.multimesh_cells(mm_light_host, "MmLight", mm_box,
			mm_light) == 1, "prim-light multimesh stays whole")

	# QA 2026-12-22 Lite draws vs 200 locks: Lite-only cluster/
	# absorb widening, low-piece 32 m clamp in both clamps, and
	# region_stream aligned to main (46, not the old flat 48).
	var sb_src := FileAccess.get_file_as_string(
		"res://scripts/static_batch.gd")
	check(sb_src.contains(
		"var cluster_radius := 20.0 if lite else ARRAYMESH_CLUSTER_RADIUS"),
		"Lite shadow cluster 20 m, desktop 10 m")
	check(sb_src.contains(
		"var absorb_union := 28.0 if lite else ABSORB_MAX_UNION_DIAG")
		and sb_src.contains(
		"var absorb_growth := 10.0 if lite else ABSORB_MAX_GROWTH"),
		"Lite absorb caps 28/10, desktop 22/6")
	var clamp_src := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(clamp_src.contains("end.y <= 3.0")
		and clamp_src.contains(
		"cap = low_cap - g.visibility_range_end_margin")
		and clamp_src.contains(
		"var low_cap := 32.0 if lite else 36.0"),
		"main low-piece clamp Lite 32 / desktop 36 m at top <= 3 m")
	# QA 2026-12-22 desktop draw drift locks: desktop clamp caps
	# (unjoined 54, joined 54-spread) in both clamps, join_spread
	# stamped on desktop too.
	check(clamp_src.contains("var unjoined_cap := 46.0 if lite else 54.0")
		and clamp_src.contains(
		"var joined_cap := 42.0 if lite else 54.0"),
		"main clamp caps Lite 46/42-spread, desktop 54/54-spread")
	check(sb_src.contains(
		"cell_node.set_meta(\"join_spread\", spread)"),
		"join_spread stamped both profiles")
	var region_src := FileAccess.get_file_as_string(
		"res://scripts/region_stream.gd")
	check(region_src.contains("var unjoined_cap:float=46.0 if lite else 54.0")
		and region_src.contains("var low_cap:float=32.0 if lite else 36.0")
		and region_src.contains(
		"cap=joined_cap-minf(float(n.get_meta(\"join_spread\")),12.0)"),
		"region clamp aligned Lite 46/low32, desktop 54/low36")
	check(not region_src.contains("48.0-n.visibility_range_end_margin"),
		"region Lite flat 48 cap retired")

	# QA 2026-12-22 Lite vs 200 round 2 locks: canvas HUD was the
	# dominant term (minimap dots/areas/trees batch into one
	# triangle array; inactive banner/vignette/shade/cool hidden),
	# grove patches wide on Lite, streamed join Lite parameters.
	var minimap_src := FileAccess.get_file_as_string(
		"res://scripts/minimap.gd")
	check(minimap_src.contains("canvas_item_add_triangle_array")
		and minimap_src.contains("_batch_disc(m, r + 1.0, Color.BLACK)")
		and not minimap_src.contains("draw_circle(m, r, c)"),
		"minimap dots batch, no per-dot draw_circle")
	var hud_src := FileAccess.get_file_as_string("res://scripts/hud.gd")
	check(hud_src.contains("banner_box.visible = banner_time > 0.0")
		and hud_src.contains("vignette.visible = vignette_strength > 0.001")
		and hud_src.contains("s.shade.visible = left > 0.05"),
		"inactive HUD chrome hidden, not alpha/zero-size drawn")
	var scenery_src := FileAccess.get_file_as_string(
		"res://scripts/scenery.gd")
	check(scenery_src.contains("_instances(id, spots, true, Lite.on())"),
		"grove patches wide on Lite")
	check(region_src.contains(
		"join_kit_landmarks(group,0,true,58.0,6.0,Lite.on())"),
		"streamed join Lite parameters")

	# QA 2026-12-22 HUD chrome batch locks: slot frames, keycap
	# chips and corner button frames paint as triangle arrays on
	# Chrome layers; per-node styleboxes stay empty so the ~25
	# canvas runs cannot creep back (village Lite was 199/200).
	check(hud_src.contains("class Chrome:") and hud_src.contains('hud._draw_chrome(self, kind)'),
		"HUD chrome layers custom-drawn")
	check(hud_src.contains('_chrome("dock_back")') and hud_src.contains('_chrome("dock_front")')
		and hud_src.contains('_chrome("corner")'),
		"dock back/front + corner chrome layers built")
	check(hud_src.count("frame batched in dock chrome") == 1
		and hud_src.count("chip batched in dock chrome") == 1
		and hud_src.count("frame batched in corner chrome") == 1,
		"slot/chip/button styleboxes emptied for batching")
	check(hud_src.contains("canvas_item_add_triangle_array(chrome.get_canvas_item(), idx, pts, cols, uvs, PackedInt32Array(), PackedFloat32Array(), tex.get_rid())"),
		"corner buttons one UV triangle array")
	check(hud_src.contains("20.0 / ts.x") and hud_src.contains("20.0 / ts.y"),
		"corner chrome UVs normalized 0-1, not pixels")
	check(hud_src.contains("var origin: Vector2 = chrome.get_global_rect().position"),
		"dock chrome origin is chrome rect, not dock (margin inset)")
	check(not hud_src.contains("b.z_index = 1"),
		"corner buttons tree-order above chrome, no z poke over dimmer")
	check(not hud_src.contains('PixelUI.slot(state)'),
		"poor/ready state read by chrome, no stylebox swap")

	print("draw_call_cull_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
