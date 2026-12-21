extends SceneTree
## Draw-call ratchet lock (opt wave 2026-12-18 19:45): per-cell Lebellia
## district meshes and interior rugs must carry a visibility range so far
## cells/rooms stop drawing. Named nodes are excluded from StaticBatch, so
## the range cannot block batching.
const District := preload("res://scripts/lebellia_district_identity.gd")
const Hospitality := preload("res://scripts/hospitality_detail.gd")
const Royal := preload("res://scripts/royal_room_detail.gd")
const Landmarks := preload("res://scripts/lebellia_landmarks.gd")
const Outer := preload("res://scripts/lebellia_outer_recipes.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
func _init() -> void:
	var w := Node3D.new()
	root.add_child(w)
	District.build(w, false)
	var cells := 0
	for n in w.get_children():
		if n is MeshInstance3D and str(n.name).begins_with("LebelliaIdentity_"):
			cells += 1
			check(n.visibility_range_end == 80.0, "district cell cull " + str(n.name))
			check(n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "district cell shadow off")
	check(cells >= 8, "district cells built: %d" % cells)
	var w2 := Node3D.new()
	root.add_child(w2)
	check(Hospitality.rug(w2, "inn", Vector3.ZERO), "hospitality rug built")
	Royal.build(w2, "lebellia_hearth", Vector3(100, 0, 0))
	var rugs := 0
	for n in w2.get_children():
		if n is MeshInstance3D and str(n.name).ends_with("WovenRug"):
			rugs += 1
			check(n.visibility_range_end == 58.0, "rug cull " + str(n.name))
	check(rugs == 2, "both rugs built: %d" % rugs)
	# VineLeaves: 24 m cell batches recentred + culled (offset-only change).
	var w3 := Node3D.new()
	root.add_child(w3)
	var buildings: Array = []
	for bx in [-60.0, -20.0, 20.0, 60.0]:
		for bz in [-50.0, 0.0, 50.0]:
			buildings.append({"x": bx, "z": bz, "w": 8.0, "d": 8.0, "h": 6.0})
	Landmarks.greenery(w3, {"buildings": buildings}, false)
	var vine_cells := 0
	var vine_leaves := 0
	for n in w3.find_children("VineLeaves_*", "MultiMeshInstance3D", true, false):
		vine_cells += 1
		check(n.visibility_range_end == 75.0, "vine cell cull " + str(n.name))
		check(n.visibility_range_end_margin == 6.0, "vine cell margin " + str(n.name))
		check(n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "vine shadow off")
		# Headless dummy renderer zeroes MultiMesh readback, so assert the
		# batch sits on its 24 m cell centre (instances are offset by it).
		check(is_equal_approx(fmod(absf(n.position.x) - 12.0, 24.0), 0.0)
			and is_equal_approx(fmod(absf(n.position.z) - 12.0, 24.0), 0.0),
			"vine batch on cell centre " + str(n.name))
		vine_leaves += n.multimesh.instance_count
	check(vine_cells >= 8, "vine cells built: %d" % vine_cells)
	check(vine_leaves > 0, "vine leaves placed: %d" % vine_leaves)
	# Outer recipes: east/west halves recentred on centroid + culled.
	var w4 := Node3D.new()
	root.add_child(w4)
	var places: Array[Transform3D] = []
	for px in [-18.0, -6.0, 6.0, 18.0]:
		places.append(Transform3D(Basis.IDENTITY, Vector3(px, 0.5, px * 0.5)))
	Outer.many(w4, BoxMesh.new(), StandardMaterial3D.new(), places)
	check(w4.get_child_count() == 2, "outer halves built: %d" % w4.get_child_count())
	var total := 0
	var centres: Array[Vector3] = []
	for n in w4.get_children():
		check(n.visibility_range_end == 73.0, "outer half cull")
		check(n.visibility_range_end_margin == 6.0, "outer half margin")
		total += n.multimesh.instance_count
		centres.append(n.position)
	check(total == places.size(), "outer instance count preserved")
	centres.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	check(centres[0].is_equal_approx(Vector3(-12, 0.5, -6)), "outer west centroid")
	check(centres[1].is_equal_approx(Vector3(12, 0.5, 6)), "outer east centroid")
	# Settlement attach families: every wrapper-built mesh range-culled
	# 62 m standard / 40 m Lite (+6 margin), shadow off. Hospitality GLBs
	# inside town_commons already cull at 58 m. Attach roots are named
	# script nodes StaticBatch never merges, so the range cannot block
	# batching (contrast underroot/props.gd P.mesh, deliberately uncullled).
	var families := {
		"town_daily_life": preload("res://scripts/town_daily_life.gd").attach(Node3D.new(), "chimecross", false),
		"regional_festivals": preload("res://scripts/regional_festivals.gd").attach(Node3D.new(), "chimecross", false),
		"settlement_quiet_corner": preload("res://scripts/settlement_quiet_corner.gd").attach(Node3D.new(), "chimecross", false),
		"town_commons": preload("res://scripts/town_commons.gd").attach(Node3D.new(), "chimecross", false),
		"town_domestic_courts": preload("res://scripts/town_domestic_courts.gd").attach(Node3D.new(), "chimecross", false),
		"hamlet_gardens": preload("res://scripts/hamlet_gardens.gd").attach(Node3D.new(), "chimecross", Vector3.ZERO, false),
		"lebellia_ward_life": preload("res://scripts/lebellia_ward_life.gd").attach(Node3D.new(), false),
	}
	var family_meshes := 0
	for fam in families:
		var node: Node3D = families[fam]
		check(node != null, fam + " attached")
		if node == null:
			continue
		root.add_child(node.get_parent() if node.get_parent() else node)
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		family_meshes += meshes.size()
		check(meshes.size() >= (3 if fam == "settlement_quiet_corner" else 2 if fam == "town_domestic_courts" else 9 if fam == "regional_festivals" else 10), # opt wave 36: festival stage prims joined 17 -> 9
			"%s meshes built: %d" % [fam, meshes.size()])
		for m in meshes:
			check(m.visibility_range_end == 62.0 or m.visibility_range_end == 58.0,
				"%s mesh cull %s = %s" % [fam, m.name, m.visibility_range_end])
			check(m.visibility_range_end_margin == 6.0, fam + " mesh margin " + str(m.name))
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				fam + " mesh shadow off " + str(m.name))
	var lite_daily: Node3D = preload("res://scripts/town_daily_life.gd").attach(Node3D.new(), "chimecross", true)
	check(lite_daily != null, "lite town_daily_life attached")
	if lite_daily != null:
		for m in lite_daily.find_children("*", "MeshInstance3D", true, false):
			check(m.visibility_range_end == 40.0 or m.visibility_range_end == 58.0,
			"lite daily mesh cull " + str(m.name))
	print("settlement family meshes culled: %d" % family_meshes)
	# Lebellia small-life clusters: local MultiMesh batches range-culled.
	var life_parent := Node3D.new()
	root.add_child(life_parent)
	var life: Node3D = preload("res://scripts/lebellia_small_life.gd").city(life_parent, Vector3(420, 0, 0), false)
	check(life != null, "small life built")
	var clusters := 0
	if life != null:
		for m in life.find_children("*", "MultiMeshInstance3D", true, false):
			clusters += 1
			check(m.visibility_range_end == 58.0, "small-life cluster cull " + str(m.name))
			check(m.visibility_range_end_margin == 6.0, "small-life cluster margin " + str(m.name))
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "small-life shadow off " + str(m.name))
	check(clusters >= 3, "small-life clusters built: %d" % clusters)
	# Settlement fauna: every critter part range-culled 48 m standard /
	# 32 m Lite (+6 margin), shadow off, all four regions.
	var fauna_meshes := 0
	for id in ["lebellia", "willowmere", "cloudgrove", "underroot"]:
		for lite in [false, true]:
			var host := Node3D.new()
			root.add_child(host)
			var fauna: Node3D = preload("res://scripts/settlement_fauna.gd").attach(host, id, lite)
			check(fauna != null, "fauna attached " + id)
			if fauna == null:
				continue
			var parts := fauna.find_children("*", "MeshInstance3D", true, false)
			fauna_meshes += parts.size()
			check(parts.size() >= (10 if lite else 15),
				"fauna %s lite=%s parts built: %d" % [id, lite, parts.size()])
			for m in parts:
				check(m.visibility_range_end == (32.0 if lite else 48.0),
					"fauna %s mesh cull %s = %s" % [id, m.name, m.visibility_range_end])
				check(m.visibility_range_end_margin == 6.0, "fauna mesh margin " + id)
				check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					"fauna mesh shadow off " + id)
	print("settlement fauna meshes culled: %d" % fauna_meshes)
	# MultiMesh patch streaming (opt 2026-12-18 22:45): lebellia flower
	# carpet quadrants + ground-cover patches recentred and range-culled;
	# instance totals preserved vs the pre-split single batches.
	var dress_parent := Node3D.new()
	root.add_child(dress_parent)
	var Dressing := preload("res://scripts/lebellia_dressing.gd")
	Dressing.flower_carpet(dress_parent)
	Dressing.ground_cover(dress_parent, StandardMaterial3D.new())
	var flower_patches := 0
	var flower_instances := 0
	var cover_patches := 0
	var cover_instances := 0
	for m in dress_parent.find_children("*", "MultiMeshInstance3D", true, false):
		check(m.visibility_range_end >= 58.0, "patch culled " + str(m.name))
		check(m.visibility_range_end_margin == 6.0, "patch margin " + str(m.name))
		check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "patch shadow off " + str(m.name))
		check(m.position.distance_to(Vector3(420, 0, 0)) > 1.0, "patch recentred off capital origin " + str(m.name))
		if str(m.name).begins_with("LebelliaFlower"):
			flower_patches += 1
			flower_instances += m.multimesh.instance_count
		elif str(m.name).begins_with("LebelliaGroundCover"):
			cover_patches += 1
			cover_instances += m.multimesh.instance_count
	check(flower_patches == 8, "flower quadrant patches: %d" % flower_patches)
	check(flower_instances > 0 and flower_instances % 2 == 0, "flower stems+petals preserved: %d" % flower_instances)
	check(cover_patches == 4, "ground-cover patches: %d" % cover_patches)
	check(cover_instances >= 100, "ground-cover instances preserved: %d" % cover_instances)
	# Unculled MultiMesh ratchet (placement 2026-12-19): Chimecross wall
	# batches cast shadows and had NO range cull (drew + shadowed from
	# anywhere); civic batches, cloudgrove life clusters likewise drew
	# from anywhere. All now recentred + 58 m/spread culled.
	var stub_src := GDScript.new()
	stub_src.source_code = "extends Node3D\nvar mats := {}\nfunc _collider(at: Vector3, size: Vector3) -> StaticBody3D:\n\tvar b := StaticBody3D.new()\n\tb.position = at\n\tadd_child(b)\n\treturn b\n"
	check(stub_src.reload() == OK, "wall world stub compiles")
	var wall_world: Node3D = stub_src.new()
	for key in ["stone", "cobble", "leaf", "wood", "window", "roof_blue"]:
		wall_world.mats[key] = StandardMaterial3D.new()
	root.add_child(wall_world)
	preload("res://scripts/chimecross_walls.gd").build(wall_world)
	var wall_batches := 0
	var wall_instances := 0
	for m in wall_world.find_children("Wall_*", "MultiMeshInstance3D", true, false):
		wall_batches += 1
		wall_instances += m.multimesh.instance_count
		check(m.visibility_range_end >= 58.0, "wall batch culled " + str(m.name))
		check(m.visibility_range_end_margin == 6.0, "wall batch margin " + str(m.name))
		# Placement 2026-12-21: detail trim batches shadow-off,
		# structural batches still cast.
		if m.name in ["Wall_leaf", "Wall_window", "Wall_metal"]:
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "wall detail shadow off " + str(m.name))
		else:
			check(m.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "wall batch still casts " + str(m.name))
		check(m.position.is_equal_approx(Vector3(-8.3, 0, -1.2)), "wall batch recentred " + str(m.name))
	check(wall_batches >= 5, "wall batches built: %d" % wall_batches)
	check(wall_instances >= 100, "wall instances preserved: %d" % wall_instances)
	var civic_batches := 0
	for region in ["lebellia", "willowmere", "cloudgrove", "underroot"]:
		var host := Node3D.new()
		root.add_child(host)
		var civic: Node3D = preload("res://scripts/regional_civic_dressing.gd").decorate(host, region, false)
		check(civic != null, "civic built " + region)
		if civic == null:
			continue
		for m in civic.find_children("Batch_*", "MultiMeshInstance3D", true, false):
			civic_batches += 1
			check(m.visibility_range_end >= 58.0, "civic batch culled %s %s" % [region, m.name])
			check(m.visibility_range_end_margin == 6.0, "civic batch margin %s %s" % [region, m.name])
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "civic shadow off %s %s" % [region, m.name])
	check(civic_batches >= 20, "civic batches built: %d" % civic_batches)
	var cg_host := Node3D.new()
	root.add_child(cg_host)
	var cg_life: Node3D = preload("res://scripts/cloudgrove_life_wave2.gd").attach(cg_host, Vector3(30, 0, -170), false)
	check(cg_life != null, "cloudgrove life built")
	var cg_clusters := 0
	if cg_life != null:
		for m in cg_life.find_children("Life_*", "MultiMeshInstance3D", true, false):
			cg_clusters += 1
			check(m.visibility_range_end >= 58.0, "cloudgrove life culled " + str(m.name))
			check(m.visibility_range_end_margin == 6.0, "cloudgrove life margin " + str(m.name))
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "cloudgrove life shadow off " + str(m.name))
	check(cg_clusters >= 10, "cloudgrove life clusters built: %d" % cg_clusters)
	# QA 2026-12-21: the last three unculled sites (known-red through
	# waves 44B-47B) — willowmere storybook batches on CENTRE,
	# cloudgrove IslandRoots recentred on centroid. Canopy batches
	# are covered by cloudgrove_canopy_smoke + the pipeline lock.
	var sb_host := Node3D.new()
	root.add_child(sb_host)
	preload("res://scripts/willowmere_storybook.gd").decorate(sb_host, false)
	var sb_batches := 0
	for m in sb_host.find_children("*", "MultiMeshInstance3D", true, false):
		sb_batches += 1
		check(m.position.is_equal_approx(Vector3(-100, 0, -75)), "storybook batch on centre")
		check(m.visibility_range_end == 84.0, "storybook batch culled")
		check(m.visibility_range_end_margin == 6.0, "storybook batch margin")
		check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "storybook shadow off")
	check(sb_batches == 5, "storybook batches built: %d" % sb_batches)
	var roots_host := Node3D.new()
	root.add_child(roots_host)
	preload("res://scripts/cloudgrove_shape.gd").roots(roots_host, Vector3(30, 0, -170), StandardMaterial3D.new())
	var island_roots := roots_host.get_node_or_null("IslandRoots") as MultiMeshInstance3D
	check(island_roots != null, "island roots built")
	if island_roots != null:
		check(island_roots.visibility_range_end >= 58.0, "island roots culled: %.0f" % island_roots.visibility_range_end)
		check(island_roots.visibility_range_end_margin == 6.0, "island roots margin")
		check(island_roots.position != Vector3.ZERO and island_roots.position.y < 0.0, "island roots recentred off origin, below islands: %s" % island_roots.position)
		check(island_roots.multimesh.instance_count > 0, "island roots instances: %d" % island_roots.multimesh.instance_count)
		check(island_roots.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "island roots shadow off (void below)")
	# Placement 2026-12-21: underroot survey-lantern omni carries
	# the standard 42/16 distance fade (tune_light parity).
	var lantern_host := Node3D.new()
	root.add_child(lantern_host)
	preload("res://scripts/underroot/props.gd").lantern(lantern_host, Vector3.ZERO, false)
	var lantern_lights := lantern_host.find_children("*", "OmniLight3D", true, false)
	check(lantern_lights.size() == 1, "survey lantern light built: %d" % lantern_lights.size())
	for l in lantern_lights:
		check(l.distance_fade_enabled, "survey lantern fade on")
		check(l.distance_fade_begin == 42.0 and l.distance_fade_length == 16.0, "survey lantern fade 42/16")
		check(not l.shadow_enabled, "survey lantern shadow off")
	# Pipeline lock: EVERY MultiMeshInstance3D creation site in scripts/
	# must set visibility_range_end within the following 20 lines, so a
	# new unculled (shadow or not) batch cannot silently regress this.
	var sites := 0
	var stack: Array[String] = ["res://scripts"]
	while not stack.is_empty():
		var dir_path: String = stack.pop_back()
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var entry := dir.get_next()
		while entry != "":
			if dir.current_is_dir():
				if not entry.begins_with("."):
					stack.append(dir_path + "/" + entry)
			elif entry.ends_with(".gd"):
				var lines := FileAccess.get_file_as_string(dir_path + "/" + entry).split("\n")
				for i in lines.size():
					if "MultiMeshInstance3D.new" in lines[i]:
						sites += 1
						var culled := false
						for j in range(i, mini(lines.size(), i + 21)):
							if "visibility_range_end" in lines[j]:
								culled = true
								break
						check(culled, "multimesh site culled %s:%d" % [entry, i + 1])
			entry = dir.get_next()
		dir.list_dir_end()
	check(sites >= 19, "multimesh sites audited: %d" % sites)
	# Pipeline lock, particles (QA 2026-12-21): every fixed ambient
	# GPUParticles3D/CPUParticles3D creation site must range-cull
	# within 20 lines. Exempt, by design: main.gd fireflies/weather
	# (repositioned onto the player every frame, cull never triggers)
	# and combat.gd bursts (sub-second one-shots at the fight).
	var p_sites := 0
	var p_stack: Array[String] = ["res://scripts"]
	while not p_stack.is_empty():
		var p_dir_path: String = p_stack.pop_back()
		var p_dir := DirAccess.open(p_dir_path)
		if p_dir == null:
			continue
		p_dir.list_dir_begin()
		var p_entry := p_dir.get_next()
		while p_entry != "":
			if p_dir.current_is_dir():
				if not p_entry.begins_with("."):
					p_stack.append(p_dir_path + "/" + p_entry)
			elif p_entry.ends_with(".gd") and p_entry not in ["main.gd", "combat.gd"]:
				var p_lines := FileAccess.get_file_as_string(p_dir_path + "/" + p_entry).split("\n")
				for i in p_lines.size():
					if "GPUParticles3D.new" in p_lines[i] or "CPUParticles3D.new" in p_lines[i]:
						p_sites += 1
						var p_culled := false
						for j in range(i, mini(p_lines.size(), i + 21)):
							if "visibility_range_end" in p_lines[j]:
								p_culled = true
								break
						check(p_culled, "particle site culled %s:%d" % [p_entry, i + 1])
			p_entry = p_dir.get_next()
		p_dir.list_dir_end()
	check(p_sites >= 3, "particle sites audited: %d" % p_sites)
	# Underroot prim join (placement 2026-12-21): routes.build merge_tree
	# joins nested Props prims region_stream's direct-children merge missed
	# (std meshes 1755 -> 1251 across 8 regions). Ceilings = measured + 4;
	# unjoined counts sit 23..180 above them, so losing the join fails here.
	var routes: GDScript = preload("res://scripts/underroot/routes.gd")
	var ceilings := {"underroot_landing": 202, "underroot_refuge": 229, "underroot_hushbell": 212, "underroot_accord": 119, "underroot_lumenwater": 174, "underroot_archive": 110, "underroot_annex": 141, "underroot_vault": 96}
	for id in routes.IDS:
		var region: Node3D = routes.build(id, false)
		root.add_child(region)
		var mesh_count := region.find_children("*", "MeshInstance3D", true, false).size()
		check(mesh_count <= ceilings[id], "underroot prim join %s meshes %d <= %d" % [id, mesh_count, ceilings[id]])
		root.remove_child(region)
		region.free()
	# merge_tree guards: scripted subtree and mesh-instance subtree untouched,
	# plain-container prims join with triangles preserved.
	var batch: GDScript = preload("res://scripts/static_batch.gd")
	var host := Node3D.new()
	root.add_child(host)
	var plain := Node3D.new()
	plain.name = "PlainBox"
	host.add_child(plain)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#a77743")
	for i in 3:
		var piece := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3.ONE
		piece.mesh = shape
		piece.material_override = mat
		piece.position = Vector3(i, 0, 0)
		plain.add_child(piece)
	var scripted := Node3D.new()
	scripted.set_script(preload("res://scripts/underroot/refuge_life.gd"))
	host.add_child(scripted)
	for i in 2:
		var piece := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3.ONE
		piece.mesh = shape
		piece.material_override = mat
		piece.position = Vector3(i, 2, 0)
		scripted.add_child(piece)
	batch.merge_tree(host)
	check(plain.get_child_count() == 1, "merge_tree joins plain container prims")
	check(scripted.get_child_count() == 2, "merge_tree leaves scripted subtree alone")
	var joined := plain.get_child(0) as MeshInstance3D
	check(joined != null and joined.mesh is ArrayMesh and joined.mesh.get_faces().size() == 108, "merge_tree preserves triangles")
	root.remove_child(host)
	host.free()
	print("unculled-multimesh lock: wall %d batches/%d inst, civic %d, cg-life %d, sites %d" % [wall_batches, wall_instances, civic_batches, cg_clusters, sites])
	print("opt_visibility_cull_smoke: %d checks, %d failures (district cells %d, vine cells %d/%d leaves)" % [checks, failures, cells, vine_cells, vine_leaves])
	quit(1 if failures else 0)
