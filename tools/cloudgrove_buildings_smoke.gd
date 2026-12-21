extends SceneTree
## Every house/tower footprint used by Cloudgrove has a baked solid model, and the models are light.
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var fails := 0
	var checks := 0
	var tris := 0
	var f := FileAccess.get_file_as_string("res://art/cloudgrove_buildings/manifest.json")
	var rows: Array = JSON.parse_string(f)
	checks += 1
	if rows.size() < 20:
		fails += 1
		print("FAIL manifest rows ", rows.size())
	for r in rows:
		tris += int(r.triangles)
		checks += 1
		if not ResourceLoader.exists("res://art/cloudgrove_buildings/%s.glb" % r.id, "PackedScene"):
			fails += 1
			print("FAIL missing ", r.id)
		if int(r.triangles) > 3000:
			fails += 1
			print("FAIL too heavy ", r.id, " ", r.triangles)
	# the footprints the source actually calls
	var src := FileAccess.get_file_as_string("res://scripts/cloudgrove.gd")
	var rx := RegEx.new()
	rx.compile("_house\\((?:world|world as Node3D), *at\\.call\\([^)]*\\), *([0-9.]+), *([0-9.]+), *([0-9.]+)")
	var seen := {}
	for m in rx.search_all(src):
		var key := "%s_%s_%s" % [str(m.get_string(1)).replace(".", "p"), str(m.get_string(2)).replace(".", "p"), str(m.get_string(3)).replace(".", "p")]
		seen[key] = true
	# QA 2026-12-21: cross-check source footprints against the manifest
	# (was print-only: a footprint with no baked model passed). Keys are
	# normalized to one decimal ("8" -> "8p0") to match manifest ids.
	checks += 1
	if seen.size() < 15:
		fails += 1
		print("FAIL source footprints ", seen.size())
	for key in seen:
		var parts: PackedStringArray = key.split("_")
		var norm := ""
		for j in parts.size():
			norm += ("_" if j > 0 else "") + ("%.1f" % float(parts[j].replace("p", "."))).replace(".", "p")
		checks += 1
		var found := false
		for r in rows:
			if ("_" + norm + "_") in String(r.id):
				found = true
		if not found:
			fails += 1
			print("FAIL footprint without baked model ", key)
	print("BUILD footprints in source: ", seen.size())
	print("BUILDINGS checks=%d failures=%d models=%d tris=%d" % [checks, fails, rows.size(), tris])
	quit(1 if fails > 0 else 0)
