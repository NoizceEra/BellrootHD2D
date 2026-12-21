extends RefCounted
## Organic floating-island shapes for Cloudgrove.
## The authored islands are axis-aligned rectangles. Everything (quests, NPCs, buildings, bridges) is placed against them, so they
## stay as each island's CORE and land only GROWS outward from them: a noisy distance field plus a few round bumps gives lobes, coves
## and rounded corners, always leaving a gap to every other island. The new land is stored as unit cells, exposed as unit-height
## Rect2 runs so rects()/walkable()/rails/minimap/tests all treat it as ordinary land, and each island gets one smooth ground mesh.
## cloudgrove.gd is reached through load() at runtime (it preloads this file).
const AMP := 4.2
const GAP := 3.4
## Set true by tools/cloudgrove_occupied_dump.gd so the scenery map is taken from the plain rectangles.
static var disabled := false
static var _protect := {}   # "x,z" cells that hold scenery (from res://data/cloudgrove_occupied.json)
static var _done := false
static var _extra := {}     # Vector2i -> island index
static var _runs: Array = []
static var _carved := {}    # Vector2i -> true: corner cells cut away so islands read round, not boxy
static var _zone := {}      # Vector2i -> true: cells in a rounded corner zone or on added land (no ornamental rails there)
static var _loops := {}     # island index -> PackedVector2Array (smoothed outer outline, local coordinates, interior on the right)
static var _cells := {}     # island index -> {Vector2i: true}

static func _cg() -> Object:
	return load("res://scripts/cloudgrove.gd")

static func areas() -> Array:
	var c = _cg()
	return c.ISLES + c.WILDS

static func protected_cell(x: int, z: int) -> bool:
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			if _protect.has("%d,%d" % [x + dx, z + dz]):
				return true
	return false

static func _noise(p: Vector2, s: float) -> float:
	return 0.5 + 0.125 * (sin(p.x * 0.41 + s) + sin(p.y * 0.37 + s * 1.7) + sin((p.x + p.y) * 0.23 - s * 0.6) + sin((p.x - p.y) * 0.29 + s * 0.5))

static func _rect_dist(r: Rect2, p: Vector2) -> float:
	var dx := maxf(maxf(r.position.x - p.x, 0.0), p.x - r.end.x)
	var dy := maxf(maxf(r.position.y - p.y, 0.0), p.y - r.end.y)
	return sqrt(dx * dx + dy * dy)

static func build() -> void:
	if _done:
		return
	_done = true
	if disabled:
		var c0 = _cg()
		for i in areas().size():
			var all0 := {}
			var r0: Rect2 = areas()[i]
			for x in range(int(r0.position.x), int(r0.end.x)):
				for z in range(int(r0.position.y), int(r0.end.y)):
					all0[Vector2i(x, z)] = true
			_cells[i] = all0
			_runs.append_array(_decompose(all0))
		return
	if FileAccess.file_exists("res://data/cloudgrove_occupied.json"):
		for key in JSON.parse_string(FileAccess.get_file_as_string("res://data/cloudgrove_occupied.json")):
			_protect[key] = true
	var c = _cg()
	# people and dungeon doors must keep their footing: protect a ring around every authored NPC and door
	var anchors: Array = []
	for k in load("res://scripts/items.gd").NPCS:
		var npc = load("res://scripts/items.gd").NPCS[k]
		if npc is Dictionary and npc.has("at") and npc.at is Vector3:
			anchors.append(npc.at)
	for k in load("res://scripts/zones.gd").DUNGEONS:
		var dg = load("res://scripts/zones.gd").DUNGEONS[k]
		if dg is Dictionary and dg.has("door"):
			anchors.append(dg.door + Vector3(-1.4, 0, 1.4))
	for a in anchors:
		var lx := floori((a as Vector3).x - c.CENTRE.x)
		var lz := floori((a as Vector3).z - c.CENTRE.z)
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				_protect["%d,%d" % [lx + dx, lz + dz]] = true
	var rs: Array = areas()
	var owner := {}
	for i in rs.size():
		var r: Rect2 = rs[i]
		for x in range(int(r.position.x), int(r.end.x)):
			for z in range(int(r.position.y), int(r.end.y)):
				owner[Vector2i(x, z)] = i
	for b in c.BRIDGES:
		var br: Rect2 = b
		for x in range(int(br.position.x), int(br.end.x)):
			for z in range(int(br.position.y), int(br.end.y)):
				if not owner.has(Vector2i(x, z)):
					owner[Vector2i(x, z)] = -2
	var isle_count: int = c.ISLES.size()
	for i in isle_count:
		var r: Rect2 = rs[i]
		var crng := RandomNumberGenerator.new()
		crng.seed = 5100 + i
		var big := minf(r.size.x, r.size.y)
		for corner in 4:
			var rad := minf(crng.randf_range(4.5, 8.0), big * 0.44)
			var sx := -1 if corner % 2 == 0 else 1
			var sz := -1 if corner < 2 else 1
			var cx := r.position.x if sx < 0 else r.end.x
			var cz := r.position.y if sz < 0 else r.end.y
			var inner := Vector2(cx - sx * rad, cz - sz * rad)
			for dx in range(int(ceil(rad))):
				for dz in range(int(ceil(rad))):
					var cell := Vector2i(int(floor(cx)) - (dx + 1 if sx > 0 else -dx), int(floor(cz)) - (dz + 1 if sz > 0 else -dz))
					var q := Vector2(cell.x + 0.5, cell.y + 0.5)
					_zone[cell] = true
					if q.distance_to(inner) > rad and r.has_point(q):
						var in_bridge := false
						for b in c.BRIDGES:
							if (b as Rect2).grow(0.6).has_point(q):
								in_bridge = true
						if not in_bridge and not protected_cell(cell.x, cell.y):
							_carved[cell] = true
	# bays: edge cells wash out where a slow noise dips; deep (up to 4 cells) wherever no scenery stands, never at a bridge mouth.
	# This is what pulls the islands visibly apart without moving a single building.
	for i in isle_count:
		var r: Rect2 = rs[i]
		for x in range(int(r.position.x), int(r.end.x)):
			for z in range(int(r.position.y), int(r.end.y)):
				var edge := minf(minf(x + 0.5 - r.position.x, r.end.x - x - 0.5), minf(z + 0.5 - r.position.y, r.end.y - z - 0.5))
				if edge > 5.4:
					continue
				var q := Vector2(x + 0.5, z + 0.5)
				var n := _noise(q * 1.45, float(i) * 3.1)
				var depth := 5.2 if n < 0.24 else (3.2 if n < 0.37 else (1.8 if n < 0.48 else 0.0))
				if depth <= 0.0 or edge > depth:
					continue
				if protected_cell(x, z):
					continue
				var near_bridge := false
				for b in c.BRIDGES:
					if (b as Rect2).grow(3.4).has_point(q):
						near_bridge = true
				if not near_bridge:
					_carved[Vector2i(x, z)] = true
					_zone[Vector2i(x, z)] = true
	for i in rs.size():
		var r: Rect2 = rs[i]
		var rng := RandomNumberGenerator.new()
		rng.seed = 7000 + i
		var bumps := []
		for k in 3:
			var t := rng.randf_range(0.15, 0.85)
			var side := rng.randi() % 4
			var a := Vector2.ZERO
			match side:
				0: a = Vector2(r.position.x + r.size.x * t, r.position.y - 0.8)
				1: a = Vector2(r.position.x + r.size.x * t, r.end.y + 0.8)
				2: a = Vector2(r.position.x - 0.8, r.position.y + r.size.y * t)
				_: a = Vector2(r.end.x + 0.8, r.position.y + r.size.y * t)
			bumps.append([a, rng.randf_range(2.0, 3.0)])
		var cand := {}
		var m := int(AMP) + 3
		for x in range(int(r.position.x) - m, int(r.end.x) + m):
			for z in range(int(r.position.y) - m, int(r.end.y) + m):
				var cell := Vector2i(x, z)
				if owner.has(cell) or _carved.has(cell):
					continue
				var p := Vector2(x + 0.5, z + 0.5)
				var dd := _rect_dist(r, p)
				if dd > AMP + 0.9:
					continue
				var d := 0.2 + (AMP - 0.2) * pow(_noise(p, float(i)), 1.5)
				var ok := dd <= d
				if not ok:
					for bm in bumps:
						if p.distance_to(bm[0]) <= bm[1]:
							ok = true
				if not ok:
					continue
				var near := false
				for dx in range(-4, 5):
					for dz in range(-4, 5):
						var o: int = owner.get(Vector2i(x + dx, z + dz), -1)
						if o >= 0 and o != i and Vector2(dx, dz).length() <= GAP:
							near = true
				if not near:
					cand[cell] = true
		# keep only land connected to the core
		var kept := {}
		var queue: Array = []
		for x in range(int(r.position.x), int(r.end.x)):
			for z in [int(r.position.y) - 1, int(r.end.y)]:
				if cand.has(Vector2i(x, z)):
					queue.append(Vector2i(x, z))
		for z in range(int(r.position.y), int(r.end.y)):
			for x in [int(r.position.x) - 1, int(r.end.x)]:
				if cand.has(Vector2i(x, z)):
					queue.append(Vector2i(x, z))
		while not queue.is_empty():
			var cell2: Vector2i = queue.pop_back()
			if kept.has(cell2):
				continue
			kept[cell2] = true
			for st in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nx: Vector2i = cell2 + st
				if cand.has(nx) and not kept.has(nx):
					queue.append(nx)
		for cell3 in kept:
			_extra[cell3] = i
			_zone[cell3] = true
			owner[cell3] = i
		var all := {}
		for x in range(int(r.position.x), int(r.end.x)):
			for z in range(int(r.position.y), int(r.end.y)):
				if not _carved.has(Vector2i(x, z)):
					all[Vector2i(x, z)] = true
		for cell4 in kept:
			all[cell4] = true
		_cells[i] = all
		_loops[i] = _smooth(_outline(all))
	# land as rectangles for rects(): merge each island's cells into row spans, then stack equal spans
	for i in rs.size():
		_runs.append_array(_decompose(_cells[i]))

static func _decompose(cells: Dictionary) -> Array:
	var rows := {}
	for cell in cells:
		if not rows.has(cell.y):
			rows[cell.y] = []
		rows[cell.y].append(cell.x)
	var spans := {}     # "x0,x1" -> rows list in order
	var out := []
	var open := {}      # "x0,x1" -> [x0, x1, z_start, z_last]
	var zs := rows.keys()
	zs.sort()
	for z in zs:
		var xs: Array = rows[z]
		xs.sort()
		var now := {}
		var start: int = xs[0]
		var last := start
		for k in range(1, xs.size() + 1):
			if k == xs.size() or xs[k] != last + 1:
				var key := "%d,%d" % [start, last]
				if open.has(key) and open[key][3] == z - 1:
					open[key][3] = z
					now[key] = open[key]
				else:
					now[key] = [start, last, z, z]
				if k < xs.size():
					start = xs[k]
					last = start
			else:
				last = xs[k]
		for key in open:
			if not now.has(key):
				var o: Array = open[key]
				out.append(Rect2(o[0], o[2], o[1] - o[0] + 1, o[3] - o[2] + 1))
		open = now
	for key in open:
		var o2: Array = open[key]
		out.append(Rect2(o2[0], o2[2], o2[1] - o2[0] + 1, o2[3] - o2[2] + 1))
	return out

static func land_rects() -> Array:
	build()
	return _runs

static func is_carved(local: Vector2) -> bool:
	build()
	return _carved.has(Vector2i(floori(local.x), floori(local.y)))

## True on added land and in the rounded corner zones: the ornamental rail posts stay off these soft edges.
static func shaped(local: Vector2) -> bool:
	build()
	return _zone.has(Vector2i(floori(local.x), floori(local.y)))

static func has_extra(local: Vector2) -> bool:  # land beyond the authored rectangles
	build()
	return _extra.has(Vector2i(floori(local.x), floori(local.y)))

static func extra_count() -> int:
	build()
	return _extra.size()

## Outer boundary of a cell set, interior always on the right of travel (x right, z down).
static func _outline(cells: Dictionary) -> PackedVector2Array:
	var edges := {}
	for cell in cells:
		var x: int = cell.x
		var z: int = cell.y
		if not cells.has(Vector2i(x, z - 1)):
			_edge(edges, Vector2i(x, z), Vector2i(x + 1, z))
		if not cells.has(Vector2i(x + 1, z)):
			_edge(edges, Vector2i(x + 1, z), Vector2i(x + 1, z + 1))
		if not cells.has(Vector2i(x, z + 1)):
			_edge(edges, Vector2i(x + 1, z + 1), Vector2i(x, z + 1))
		if not cells.has(Vector2i(x - 1, z)):
			_edge(edges, Vector2i(x, z + 1), Vector2i(x, z))
	var best := PackedVector2Array()
	var best_area := -1.0
	while not edges.is_empty():
		var start: Vector2i = edges.keys()[0]
		var loop := PackedVector2Array()
		var at := start
		var guard := 0
		while guard < 20000:
			guard += 1
			loop.append(Vector2(at))
			var outs: Array = edges.get(at, [])
			if outs.is_empty():
				break
			var nxt: Vector2i = outs.pop_back()
			if outs.is_empty():
				edges.erase(at)
			else:
				edges[at] = outs
			at = nxt
			if at == start:
				break
		var area := absf(_area(loop))
		if area > best_area:
			best_area = area
			best = loop
	return best

static func _edge(edges: Dictionary, a: Vector2i, b: Vector2i) -> void:
	if not edges.has(a):
		edges[a] = []
	edges[a].append(b)

static func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		s += a.x * b.y - b.x * a.y
	return s * 0.5

static func _smooth(p: PackedVector2Array) -> PackedVector2Array:
	var cur := p
	for pass_i in 2:
		var nxt := PackedVector2Array()
		for i in cur.size():
			var a := cur[i]
			var b := cur[(i + 1) % cur.size()]
			nxt.append(a * 0.75 + b * 0.25)
			nxt.append(a * 0.25 + b * 0.75)
		cur = nxt
	return cur

static func outline(i: int) -> PackedVector2Array:
	build()
	return _loops.get(i, PackedVector2Array())

## Evenly spaced points on an island outline: [local position, outward normal, yaw along the edge].
static func samples(i: int, step: float, rng: RandomNumberGenerator = null) -> Array:
	var loop := outline(i)
	var out := []
	if loop.size() < 3:
		return out
	var carry := 0.0
	for k in loop.size():
		var a := loop[k]
		var b := loop[(k + 1) % loop.size()]
		var seg := b - a
		var len := seg.length()
		if len < 0.0001:
			continue
		var t := seg / len
		var pos := carry
		while pos < len:
			out.append([a + t * pos, Vector2(t.y, -t.x), atan2(t.x, t.y)])
			pos += step * (rng.randf_range(0.8, 1.25) if rng != null else 1.0)
		carry = pos - len
	return out

## One smooth slab per island: grass top at y 0, earth skirt one unit deep. Null if the outline is unusable (caller keeps its box).
static func ground(world: Node, i: int, centre: Vector3, top_mat: Material, side_mat: Material) -> MeshInstance3D:
	var loop := outline(i)
	if loop.size() < 6:
		return null
	var tri := Geometry2D.triangulate_polygon(loop)
	if tri.is_empty():
		return null
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(0, tri.size(), 3):
		var pts := [loop[tri[k]], loop[tri[k + 1]], loop[tri[k + 2]]]
		var cr: float = (pts[1] - pts[0]).cross(pts[2] - pts[0])
		if cr < 0.0:
			pts = [pts[0], pts[2], pts[1]]
		# triangle is clockwise seen from above in (x,z) when cr>0 with z down; Godot wants a front face looking up
		for q in [pts[0], pts[1], pts[2]]:
			top.set_uv(q * 0.1)
			top.add_vertex(Vector3(q.x, 0.0, q.y))
	top.generate_normals()
	var mesh := top.commit()
	var side := SurfaceTool.new()
	side.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in loop.size():
		var a := loop[k]
		var b := loop[(k + 1) % loop.size()]
		var ta := Vector3(a.x, 0.0, a.y)
		var tb := Vector3(b.x, 0.0, b.y)
		var ba := Vector3(a.x, -1.0, a.y)
		var bb := Vector3(b.x, -1.0, b.y)
		for v in [ta, tb, bb, ta, bb, ba]:
			side.set_uv(Vector2(v.x, v.y) * 0.3)
			side.add_vertex(v)
	side.generate_normals()
	mesh = side.commit(mesh)
	mesh.surface_set_material(0, top_mat)
	mesh.surface_set_material(1, side_mat)
	var node := MeshInstance3D.new()
	node.name = "IslandGround_%d" % i
	node.mesh = mesh
	node.position = centre
	world.add_child(node)
	return node

## Stalactites under every island, one MultiMesh: taller toward the middle, so each land mass hangs from a rocky root.
static func roots(world: Node, centre: Vector3, mat: Material) -> void:
	build()
	var rng := RandomNumberGenerator.new()
	rng.seed = 6150
	var cone := CylinderMesh.new()
	cone.top_radius = 1.0
	cone.bottom_radius = 0.08
	cone.height = 1.0
	cone.radial_segments = 7
	cone.material = mat
	var spots: Array = []
	for i in _cells:
		var cells: Dictionary = _cells[i]
		var keys := cells.keys()
		var n := clampi(int(keys.size() / 38.0), 3, 20)
		var mid := Vector2.ZERO
		for k in keys:
			mid += Vector2(k.x + 0.5, k.y + 0.5)
		mid /= keys.size()
		var far := 1.0
		for k in keys:
			far = maxf(far, Vector2(k.x + 0.5, k.y + 0.5).distance_to(mid))
		for j in n:
			var cell: Vector2i = keys[rng.randi() % keys.size()]
			var p := Vector2(cell.x + 0.5, cell.y + 0.5)
			var core := 1.0 - p.distance_to(mid) / far
			var h := 2.6 + core * 6.5 + rng.randf_range(0.0, 2.0)
			var w := rng.randf_range(1.5, 2.6) * (0.7 + core * 0.7)
			spots.append(Transform3D(Basis().scaled(Vector3(w, h, w)), centre + Vector3(p.x, -1.0 - h * 0.5, p.y)))
	# Draw-call ratchet (QA 2026-12-21): IslandRoots sat at the origin
	# with no range cull (shadow-casting) and drew from anywhere.
	# Recentring on the batch centroid + 58 m/spread cull (patch
	# convention) keeps every root's world transform identical.
	var centroid := Vector3.ZERO
	for t in spots:
		centroid += (t as Transform3D).origin
	centroid /= maxf(1.0, float(spots.size()))
	var spread := 0.0
	for t in spots:
		spread = maxf(spread, Vector2(t.origin.x - centroid.x, t.origin.z - centroid.z).length())
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = cone
	many.instance_count = spots.size()
	for i in spots.size():
		var t: Transform3D = spots[i]
		t.origin -= centroid
		many.set_instance_transform(i, t)
	var node := MultiMeshInstance3D.new()
	node.name = "IslandRoots"
	node.position = centroid
	node.multimesh = many
	node.visibility_range_end = 58.0 + ceilf(spread)
	node.visibility_range_end_margin = 6.0
	# Cones hang below the islands; their shadow lands in void.
	# Shadow-off saves the PSSM draws, silhouette unchanged.
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(node)

## Slides every small prop that stands on a cut cell inward onto the nearest land. Run once, after all scenery is built.
static func relocate(world: Node, centre: Vector3) -> int:
	build()
	if _carved.is_empty():
		return 0
	var cg = _cg()
	var cache := {}
	var moved := 0
	var stack: Array = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if not (n is MeshInstance3D):
			continue
		var m := n as MeshInstance3D
		if m.mesh == null or m.name.begins_with("IslandGround") or m.name == "IslandRoots":
			continue
		var box: AABB = m.global_transform * m.get_aabb()
		if box.size.x > 2.6 or box.size.z > 2.6 or box.end.y > 3.4 or box.end.y < 0.05:
			continue
		var mid := box.get_center()
		var local := Vector2(mid.x - centre.x, mid.z - centre.z)
		var cell := Vector2i(floori(local.x), floori(local.y))
		if not _carved.has(cell):
			continue
		if not cache.has(cell):
			var best := Vector2.ZERO
			var found := false
			for ring in range(1, 20):
				var bd := 99.0
				for dx in range(-ring, ring + 1):
					for dz in range(-ring, ring + 1):
						if maxi(absi(dx), absi(dz)) != ring:
							continue
						var q := Vector2(cell.x + dx + 0.5, cell.y + dz + 0.5)
						if cg.walkable(centre.x + q.x, centre.z + q.y) and not _carved.has(Vector2i(floori(q.x), floori(q.y))):
							var dd := q.distance_to(local)
							if dd < bd:
								bd = dd
								best = q
				if bd < 98.0:
					found = true
					break
			cache[cell] = (best - local + (best - local).normalized() * 0.9) if found else Vector2.ZERO
		var delta: Vector2 = cache[cell]
		if delta != Vector2.ZERO:
			m.global_position += Vector3(delta.x, 0.0, delta.y)
			moved += 1
	return moved
