extends SceneTree
## Draw-call ratchet lock (opt wave 2026-12-18 19:45): per-cell Lebellia
## district meshes and interior rugs must carry a visibility range so far
## cells/rooms stop drawing. Named nodes are excluded from StaticBatch, so
## the range cannot block batching.
const District := preload("res://scripts/lebellia_district_identity.gd")
const Hospitality := preload("res://scripts/hospitality_detail.gd")
const Royal := preload("res://scripts/royal_room_detail.gd")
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
	print("opt_visibility_cull_smoke: %d checks, %d failures (district cells %d)" % [checks, failures, cells])
	quit(1 if failures else 0)
