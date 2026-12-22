extends SceneTree
## Cloudgrove ending in-place join lock (placement 2026-12-21):
## cg_tie 4 prims -> 1 mesh, cg_free 12 prims -> 2 meshes under
## named holders, 58+6 range, shadow off, tris preserved, and
## Cloud.apply() group toggle shows exactly the chosen ending.
const Main := preload("res://main.tscn")
const Cloud := preload("res://scripts/cloudgrove.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
func _initialize() -> void: call_deferred("run")
func audit_holder(holder: Node, label: String, meshes_want: int,
		tris_want: int, span_want: float) -> void:
	var meshes := holder.find_children("*", "MeshInstance3D", true, false)
	check(meshes.size() == meshes_want,
		"%s joined meshes %d == %d" % [label, meshes.size(), meshes_want])
	var tris := 0
	for m in meshes:
		var mi := m as MeshInstance3D
		check(mi.visibility_range_end == 58.0
			and mi.visibility_range_end_margin == 6.0,
			"%s range 58+6" % label)
		check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"%s shadow off" % label)
		check(mi.get_aabb().size.x > span_want,
			"%s baked span %.1f > %.1f" % [label, mi.get_aabb().size.x, span_want])
		for s in mi.mesh.get_surface_count():
			tris += mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX].size() / 3
	check(tris == tris_want, "%s tris preserved %d == %d" % [label, tris, tris_want])
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	w.region_stream.ensure("cloudgrove")
	await process_frame
	check(w.region_stream.live.has("cloudgrove"), "cloudgrove live")
	if w.region_stream.live.has("cloudgrove"):
		var group: Node3D = w.region_stream.live.cloudgrove.root
		var tie := group.get_node_or_null("CgTie")
		var free := group.get_node_or_null("CgFree")
		check(tie != null, "CgTie holder intact")
		check(free != null, "CgFree holder intact")
		check(get_nodes_in_group("cg_tie").size() == 1, "cg_tie is the holder")
		check(get_nodes_in_group("cg_free").size() == 1, "cg_free is the holder")
		if tie != null:
			# 2 ropes + 2 knots, 8-seg cylinders: 48 tris each.
			audit_holder(tie, "cg_tie", 1, 192, 10.0)
		if free != null:
			# 6 masts (6-seg cyl, 36 tris) + 6 sails (box, 12 tris).
			audit_holder(free, "cg_free", 2, 288, 20.0)
		Cloud.apply(w, "tie")
		check(tie.visible and not free.visible, "apply tie shows tethers only")
		Cloud.apply(w, "free")
		check(free.visible and not tie.visible, "apply free shows sails only")
		Cloud.apply(w, "")
		check(not tie.visible and not free.visible, "apply none hides both")
	var src := FileAccess.get_file_as_string("res://scripts/region_stream.gd")
	check('"CgTie","CgFree"' in src, "JOIN_EXCLUDE lock")
	print("cg_tie_free_join_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
