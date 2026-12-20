extends SceneTree
## Loads every Cloudgrove wave-2 GLB listed in MANIFEST.json and checks it against the manifest.
## Run after an import: godot --headless --path . --script res://tools/cloudgrove_wave2_assets_smoke.gd
const DIR := "res://art/models/cloudgrove_wave2/"
const BUDGET := 1500
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
		print("FAIL ", label)

func _initialize() -> void:
	var f := FileAccess.open(DIR + "MANIFEST.json", FileAccess.READ)
	check(f != null, "manifest readable")
	if f == null:
		_finish()
		return
	var man: Dictionary = JSON.parse_string(f.get_as_text())
	var props: Array = man.get("props", [])
	check(props.size() >= 8, "at least 8 props (%d)" % props.size())
	for p in props:
		_check_prop(p)
	_finish()

func _check_prop(p: Dictionary) -> void:
	var id: String = p["id"]
	var scene := load(DIR + id + ".glb") as PackedScene
	check(scene != null, id + " loads")
	if scene == null:
		return
	var root := scene.instantiate()
	var meshes: Array = []
	_collect(root, meshes)
	check(meshes.size() == int(p["meshes"]), "%s mesh count %d == %d" % [id, meshes.size(), int(p["meshes"])])
	var mats := {}
	var tris := 0
	var aabb := AABB()
	var first := true
	for mi in meshes:
		var m: Mesh = mi.mesh
		for s in m.get_surface_count():
			var mat := m.surface_get_material(s)
			check(mat != null, id + " surface has material")
			if mat != null:
				mats[mat] = true
			var arr := m.surface_get_arrays(s)
			var idx = arr[Mesh.ARRAY_INDEX]
			tris += (idx.size() if idx != null else arr[Mesh.ARRAY_VERTEX].size()) / 3
		var box: AABB = mi.global_transform * m.get_aabb() if mi.is_inside_tree() else mi.transform * m.get_aabb()
		aabb = box if first else aabb.merge(box)
		first = false
	check(mats.size() == (p["materials"] as Array).size(), "%s material count %d == %d" % [id, mats.size(), (p["materials"] as Array).size()])
	check(tris == int(p["tris"]), "%s tris %d == manifest %d" % [id, tris, int(p["tris"])])
	check(tris < BUDGET and tris > 0, "%s tris under budget" % id)
	var sz := aabb.size
	var want: Array = p["size_m"]
	check(sz.x > .1 and sz.y > .1 and sz.z > .1 or id == "cloud_moss_tuft", id + " AABB non-degenerate")
	check(sz.x < 6.0 and sz.y < 5.0 and sz.z < 6.0, "%s AABB sane %s" % [id, str(sz)])
	check(absf(sz.x - float(want[0])) < .02 and absf(sz.y - float(want[1])) < .02 and absf(sz.z - float(want[2])) < .02,
		"%s AABB matches manifest %s vs %s" % [id, str(sz), str(want)])
	check(absf(aabb.position.y) < .03, "%s pivot at base (min y %.3f)" % [id, aabb.position.y])
	print("%s tris=%d mats=%d size=%s" % [id, tris, mats.size(), str(sz)])
	root.free()

func _collect(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)

func _finish() -> void:
	print("cloudgrove wave2 smoke: %d checks, failures: %d" % [checks, failures])
	quit(1 if failures > 0 else 0)
