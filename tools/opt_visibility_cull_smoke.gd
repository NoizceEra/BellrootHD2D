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
		check(meshes.size() >= (3 if fam == "settlement_quiet_corner" else 2 if fam == "town_domestic_courts" else 10),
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
	print("opt_visibility_cull_smoke: %d checks, %d failures (district cells %d, vine cells %d/%d leaves)" % [checks, failures, cells, vine_cells, vine_leaves])
	quit(1 if failures else 0)
