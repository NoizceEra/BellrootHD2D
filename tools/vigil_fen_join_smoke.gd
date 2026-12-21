extends SceneTree
## LanternVigil/FenGather in-place join lock (placement 2026-12-21):
## JOIN_EXCLUDE toggle holders joined/stamped in their builders —
## vigil 8 prims -> 2 meshes by material, gather prims + label
## 58+6, FenRepair prims 58+6, all shadow-off. Toggle contracts
## (refresh_festival / refresh_markers holder visibility) survive.
const Main := preload("res://main.tscn")
const Willow := preload("res://scripts/willowmere.gd")
const Fen := preload("res://scripts/willowmere_fen.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
func _initialize() -> void: call_deferred("run")
func audit_pieces(holder: Node, label: String) -> int:
	var meshes := holder.find_children("*", "MeshInstance3D", true, false)
	for m in meshes:
		var mi := m as MeshInstance3D
		check(mi.visibility_range_end == 58.0 and mi.visibility_range_end_margin == 6.0,
			"%s range 58+6" % label)
		check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"%s shadow off" % label)
	return meshes.size()
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	w.region_stream.ensure("willowmere")
	await process_frame
	check(w.region_stream.live.has("willowmere"), "willowmere live")
	if w.region_stream.live.has("willowmere"):
		var group: Node3D = w.region_stream.live.willowmere.root
		var vigil := group.get_node_or_null("LanternVigil")
		check(vigil != null, "LanternVigil holder intact")
		if vigil != null:
			var count := audit_pieces(vigil, "vigil")
			check(count == 2, "vigil joined 8 prims -> 2 meshes: %d" % count)
			w.game.flags["willow_festival"] = true
			Willow.refresh_festival(w.game)
			check(vigil.visible, "vigil toggle on works")
			w.game.flags["willow_festival"] = false
			Willow.refresh_festival(w.game)
			check(not vigil.visible, "vigil toggle off works")
	w.region_stream.ensure("willowmere_fen")
	await process_frame
	check(w.region_stream.live.has("willowmere_fen"), "fen live")
	if w.region_stream.live.has("willowmere_fen"):
		var group: Node3D = w.region_stream.live.willowmere_fen.root
		var gathers := group.find_children("FenGather_*", "Node3D", true, false)
		check(gathers.size() == Fen.GATHERS.size(),
			"FenGather holders intact: %d" % gathers.size())
		for g in gathers:
			var count := audit_pieces(g, str(g.name))
			check(count == 2, "%s prims stamped: %d" % [g.name, count])
			for l in g.find_children("*", "Label3D", true, false):
				check((l as Label3D).visibility_range_end == 58.0,
					"%s label range 58" % g.name)
		for id in Fen.SLUICES:
			var repair := group.get_node_or_null("FenRepair_" + id) as MeshInstance3D
			check(repair != null, "FenRepair_" + id + " intact")
			if repair != null:
				check(repair.visibility_range_end == 58.0
					and repair.visibility_range_end_margin == 6.0,
					"FenRepair_" + id + " range 58+6")
				check(repair.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					"FenRepair_" + id + " shadow off")
		# Toggle contract: gathered hides, repaired shows.
		var first_id: String = Fen.GATHERS.keys()[0]
		if not first_id in w.game.flags.chests:
			w.game.flags.chests.append(first_id)
		Fen.refresh_markers(w.game)
		check(not group.get_node("FenGather_" + first_id).visible,
			"gather toggle hides after collect")
	print("vigil_fen_join_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
