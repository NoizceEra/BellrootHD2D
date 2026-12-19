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

	print("draw_call_cull_smoke: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
