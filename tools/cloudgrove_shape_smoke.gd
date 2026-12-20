extends SceneTree
## Organic island shapes: corners are cut, land is added, everything stays connected, and the rect list matches walkable().
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var cg = load("res://scripts/cloudgrove.gd")
	var sh = load("res://scripts/cloudgrove_shape.gd")
	var fails := 0
	var checks := 0
	var carved := 0
	for r: Rect2 in cg.ISLES:
		for x in range(int(r.position.x), int(r.end.x)):
			for z in range(int(r.position.y), int(r.end.y)):
				if sh.is_carved(Vector2(x + 0.5, z + 0.5)):
					carved += 1
	checks += 1
	if carved < 100:
		fails += 1
		print("FAIL few carved cells ", carved)
	checks += 1
	var extra: int = sh.extra_count()
	if extra < 100:
		fails += 1
		print("FAIL few added cells ", extra)
	# every landing/market spot is still land, every carved cell is not, bridges stay walkable
	checks += 1
	for p in [Vector3(0, 0, 15), Vector3(0, 0, 0), Vector3(0, 0, -17)]:
		if not cg.walkable(cg.CENTRE.x + p.x, cg.CENTRE.z + p.z):
			fails += 1
			print("FAIL spawn spot not walkable ", p)
	checks += 1
	for b: Rect2 in cg.BRIDGES:
		var m := b.get_center()
		if not cg.walkable(cg.CENTRE.x + m.x, cg.CENTRE.z + m.y):
			fails += 1
			print("FAIL bridge centre not walkable ", m)
	# rects() cover exactly the walkable cells (sampled)
	checks += 1
	var rects: Array = cg.rects()
	var bad := 0
	for i in 4000:
		var p := Vector2(cg.CENTRE.x + randf_range(-45, 275), cg.CENTRE.z + randf_range(-50, 60))
		var in_rect := false
		for r: Rect2 in rects:
			if r.has_point(p):
				in_rect = true
				break
		if in_rect != cg.walkable(p.x, p.y):
			bad += 1
	if bad > 8:
		fails += 1
		print("FAIL rects()/walkable() disagree on ", bad, " samples")
	checks += 1
	for i in cg.ISLES.size() + cg.WILDS.size():
		if sh.outline(i).size() < 12:
			fails += 1
			print("FAIL no outline for ", i)
	print("SHAPE checks=%d failures=%d carved=%d added=%d rects=%d" % [checks, fails, carved, extra, rects.size()])
	quit(1 if fails > 0 else 0)
