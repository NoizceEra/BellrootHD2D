extends SceneTree
## Lebellia festival/caravan join lock (placement 2026-12-21):
## season displays (22 prims each) and the parked caravan (29
## prims) join via merged_prop_mesh into named holders, range
## 58+6, shadow off. Toggle contract (one season visible,
## decorate_season flips by name) must survive.
const Main := preload("res://main.tscn")
const City := preload("res://scripts/lebellia.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
func _initialize() -> void: call_deferred("run")
func audit_holder(holder: Node, max_surfaces: int, label: String) -> void:
	check(holder != null, label + " holder exists")
	if holder == null:
		return
	var meshes := holder.find_children("*", "MeshInstance3D", true, false)
	check(meshes.size() >= 1, "%s has joined mesh (%d)" % [label, meshes.size()])
	var surfaces := 0
	for m in meshes:
		var mi := m as MeshInstance3D
		surfaces += mi.mesh.get_surface_count()
		check(mi.visibility_range_end == 58.0 and mi.visibility_range_end_margin == 6.0,
			"%s range 58+6" % label)
		check(mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"%s shadow off" % label)
	check(surfaces <= max_surfaces, "%s surfaces %d <= %d" % [label, surfaces, max_surfaces])
	print("festival_join %s meshes=%d surfaces=%d" % [label, meshes.size(), surfaces])
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	w.region_stream.ensure("lebellia")
	await process_frame
	check(w.region_stream.live.has("lebellia"), "lebellia live")
	if w.region_stream.live.has("lebellia"):
		var group: Node3D = w.region_stream.live["lebellia"].root
		var festival := group.get_node_or_null("LebelliaFestival")
		check(festival != null, "LebelliaFestival holder intact")
		if festival != null:
			check(festival.get_child_count() == 4, "four seasons: %d" % festival.get_child_count())
			var shown := 0
			for child in festival.get_children():
				if child.visible: shown += 1
				audit_holder(child, 3, "season " + str(child.name))
			check(shown == 1, "one season shown: %d" % shown)
			City.decorate_season(w, "Stillwater")
			check(festival.get_node("Stillwater").visible and not festival.get_node("Seedwake").visible,
				"season toggle still works")
		audit_holder(group.get_node_or_null("LebelliaParkedCaravan"), 4, "caravan")
	print("lebellia_festival_join checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
