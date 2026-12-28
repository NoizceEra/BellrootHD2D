extends SceneTree
## Streamed nested-prim join lock (placement 2026-12-21): region_stream
## ranges nested unnamed prims 58+6 and cluster-joins streamed regions
## before the Lite clamp (generalizing Underroot #609). Ceilings are
## measured std surfaces + 5; unjoined counts sit far above them
## (lebellia 1377, silk 142, windgrass 213, frontier 245). Toggle
## holders (LanternVigil/LebelliaFestival/FenGather_/cg groups) must
## survive so their visibility toggles keep working; vigil/gather
## prims join/stamp in place in their builders (vigil_fen_join).
const Main := preload("res://main.tscn")
const Lite := preload("res://scripts/lite.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
func _initialize() -> void: call_deferred("run")
func audit(label: String, group: Node, ceiling: int, range0_ceiling: int) -> void:
	var meshes := group.find_children("*", "MeshInstance3D", true, false)
	if not Lite.on():
		check(meshes.size() <= ceiling, "%s meshes %d <= %d" % [label, meshes.size(), ceiling])
	var range0 := 0
	for m in meshes:
		if (m as MeshInstance3D).visibility_range_end == 0.0:
			range0 += 1
	if not Lite.on():
		check(range0 <= range0_ceiling, "%s range-0 %d <= %d" % [label, range0, range0_ceiling])
	print("streamed_join %s meshes=%d range0=%d" % [label, meshes.size(), range0])
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	var ceilings := {"lebellia": [1277, 311], "cloudgrove": [826, 98],
		"willowmere": [472, 33], "willowmere_fen": [748, 38],
		"lebellia_silkterrace": [100, 13], "crown_southwest": [72, 14],
		"dungeon:sunken": [46, 11]}
	for id in ceilings:
		w.region_stream.ensure(id)
		await process_frame
		check(w.region_stream.live.has(id), id + " live")
		if not w.region_stream.live.has(id):
			continue
		var group: Node3D = w.region_stream.live[id].root
		audit(id, group, ceilings[id][0], ceilings[id][1])
		if id == "lebellia":
			var festival := group.get_node_or_null("LebelliaFestival")
			check(festival != null, "LebelliaFestival holder intact")
			if festival != null:
				check(festival.get_child_count() == 4, "festival seasons intact: %d" % festival.get_child_count())
				var shown := 0
				for child in festival.get_children():
					if child.visible: shown += 1
				check(shown == 1, "one season shown: %d" % shown)
				preload("res://scripts/lebellia.gd").decorate_season(w, "Harvestsong")
				check(festival.get_node("Harvestsong").visible, "season toggle still works")
		if id == "cloudgrove":
			for side in ["cg_tie", "cg_free"]:
				var pieces := get_nodes_in_group(side)
				check(pieces.size() == 1, side + " holder intact: %d" % pieces.size())
				var want := 1 if side == "cg_tie" else 2
				check(pieces[0].find_children("*", "MeshInstance3D", true, false).size() == want,
					side + " prims joined in place under holder")
			preload("res://scripts/cloudgrove.gd").apply(w, "tie")
			for n in get_nodes_in_group("cg_tie"):
				check(n.visible, "cg_tie shown after apply")
			for n in get_nodes_in_group("cg_free"):
				check(not n.visible, "cg_free hidden after apply")
		if id == "willowmere":
			var vigil := group.get_node_or_null("LanternVigil")
			check(vigil != null, "LanternVigil holder intact")
			if vigil != null:
				check(vigil.find_children("*", "MeshInstance3D", true, false).size() == 2,
					"vigil prims joined in place under holder")
				w.game.flags["willow_festival"] = true
				preload("res://scripts/willowmere.gd").refresh_festival(w.game)
				check(vigil.visible, "vigil toggle on works")
				w.game.flags["willow_festival"] = false
				preload("res://scripts/willowmere.gd").refresh_festival(w.game)
				check(not vigil.visible, "vigil toggle off works")
		if id == "willowmere_fen":
			var gathers := group.find_children("FenGather_*", "Node3D", true, false)
			check(gathers.size() >= 3, "FenGather holders intact: %d" % gathers.size())
			for g in gathers:
				var pieces := g.find_children("*", "MeshInstance3D", true, false)
				check(pieces.size() == 2,
					"gather prims stamped under " + str(g.name))
				for piece in pieces:
					# QA 2026-12-22: low-piece height gate 2 -> 3 m, so
					# gather prims clamp to desktop low cap 36. QA
					# 2026-12-28: Dec 23 phone fix (1345db68) made the
					# clamp one distance, margin 0 (was end 30 + margin
					# 6, which hid walls/paving after Continue).
					check((piece as MeshInstance3D).visibility_range_end == 36.0
						and (piece as MeshInstance3D).visibility_range_end_margin == 0.0,
						"gather prim range 36/0 under " + str(g.name)
						+ " got " + str((piece as MeshInstance3D).visibility_range_end)
						+ "/" + str((piece as MeshInstance3D).visibility_range_end_margin))
		w.region_stream._discard(id)
		await process_frame
	# Gated builders (not in the native registry): same wrap ensure()
	# uses — group, merge, join — via the region_stream instance.
	var exterior = load("res://scripts/underroot/exterior_story.gd")
	var raw := {}
	for id in exterior.ids():
		var beyond: Node3D = load("res://scripts/underroot/exterior_region.gd").build(id, Lite.on())
		if beyond:
			beyond.position = exterior.center(id)
			raw[id] = beyond
	raw["windgrass"] = load("res://scripts/underroot/windgrass_region.gd").build(Lite.on())
	raw["frontier"] = load("res://scripts/underroot/great_plains_region.gd").build(Lite.on())
	var raw_ceilings := {"briarwood_commons": [75, 14], "highwind_ridge": [61, 13],
		"windgrass": [121, 26], "frontier": [145, 35]}
	for id in raw:
		var group := Node3D.new()
		group.name = "Region_" + id
		root.add_child(group)
		group.add_child(raw[id])
		preload("res://scripts/static_batch.gd").merge(group)
		w.region_stream._join_streamed(group)
		audit(id, group, raw_ceilings[id][0], raw_ceilings[id][1])
		root.remove_child(group)
		group.free()
	# Margin 6.0 is load-bearing: -1 (grid cells) halves the win silently.
	var src := FileAccess.get_file_as_string("res://scripts/region_stream.gd")
	check("join_kit_landmarks(group,0,true,58.0,6.0,Lite.on())" in src, "streamed join margin+lite lock")
	check(src.count("_join_streamed(group)") >= 2, "join wired capital+ensure")
	check("_join_streamed(prep_root)" in src, "join wired cloud finish")
	print("streamed_join_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
