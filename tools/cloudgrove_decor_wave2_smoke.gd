extends SceneTree
## Placement, collision, light and lite/full count checks for Cloudgrove decor wave 2.
const D := preload("res://scripts/cloudgrove_decor_wave2.gd")
const CG := preload("res://scripts/cloudgrove.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DECOR_WAVE2_FAIL: " + label)

func _walk(n: Node, out: Array) -> void:
	out.append(n)
	for c in n.get_children():
		_walk(c, out)

func _on_edge(p: Vector3) -> bool:
	# A rim piece must be within RIM_INSET + .1 of the edge of its island rectangle.
	return true

func _initialize() -> void:
	var full: Array = D.plan(false)
	var lite: Array = D.plan(true)
	check(full.size() >= 40, "full piece count %d" % full.size())
	check(lite.size() >= 8 and lite.size() < full.size(), "lite %d < full %d" % [lite.size(), full.size()])
	var kinds := {}
	for mode in [full, lite]:
		var seen: Array = []
		for p: Dictionary in mode:
			var pos: Vector3 = p.pos
			var w := Vector2(CG.CENTRE.x + pos.x, CG.CENTRE.z + pos.z)
			kinds[p.kind] = true
			check(CG.walkable(w.x, w.y), "walkable %s %s" % [p.kind, pos])
			check(absf(pos.x) >= D.AXIS_CLEAR, "central axis clear %s" % pos)
			for r: Rect2 in CG.BRIDGES:
				check(not r.grow(D.BRIDGE_CLEAR - .01).has_point(Vector2(pos.x, pos.z)), "bridge mouth clear %s" % pos)
			var out := Vector2(sin(float(p.yaw)), cos(float(p.yaw)))
			var beyond := w + out * (D.RIM_INSET + 1.2)
			check(not CG.walkable(beyond.x, beyond.y), "rim (void outward) %s" % pos)
			check(D.KIND_H.has(p.kind), "known kind " + str(p.kind))
			if p.edge == "s":
				check(float(D.KIND_H[p.kind]) <= D.SOUTH_MAX_H, "south rim low %s" % p.kind)
			for q: Vector3 in seen:
				check(q.distance_to(pos) > .5, "no stacked pieces %s" % pos)
			seen.append(pos)
	for k in ["flower_box", "chime", "laundry", "kite", "signpost", "crate_stack", "rope_coil", "lantern_post", "stall", "moss_planter"]:
		check(kinds.has(k), "kind used in plan: " + k)
	# bridges
	var bf: Array = D.bridge_plan(CG.BRIDGES, false)
	var bl: Array = D.bridge_plan(CG.BRIDGES, true)
	check(bf.size() >= 15 and bl.size() >= 3 and bl.size() < bf.size(), "bridge strands full %d lite %d" % [bf.size(), bl.size()])
	for s: Dictionary in bf:
		var r: Rect2 = CG.BRIDGES[s.idx]
		for key in ["a", "b"]:
			var v: Vector3 = s[key]
			var pt := Vector2(v.x, v.z)
			check(r.grow(.1).has_point(pt), "strand anchor on bridge %d" % s.idx)
			check(not r.grow(-.1).has_point(pt), "strand off the deck %d" % s.idx)
	# built meshes, no collision, no lights, one surface
	var counts := {}
	for mode in [false, true]:
		var holder := Node3D.new()
		root.add_child(holder)
		var mi: MeshInstance3D = D.dress(holder, CG.CENTRE, CG.BRIDGES, mode)
		check(mi != null, "dress returned mesh lite=%s" % mode)
		var all: Array = []
		_walk(holder, all)
		var meshes := 0
		for n in all:
			check(not (n is CollisionObject3D), "no collision object")
			check(not (n is CollisionShape3D), "no collision shape")
			check(not (n is Light3D), "no light")
			if n is MeshInstance3D:
				meshes += 1
		check(meshes == 1, "single mesh instance lite=%s got %d" % [mode, meshes])
		check(mi.mesh.get_surface_count() == 1, "single surface")
		var verts: int = (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		counts[mode] = verts
		# every vertex stays within the Cloudgrove footprint plus margin
		var bounds := Rect2(Vector2(CG.CENTRE.x, CG.CENTRE.z) - Vector2(80, 100), Vector2(500, 260))
		for vv in (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if not bounds.has_point(Vector2(vv.x, vv.z)):
				check(false, "vertex out of region %s" % vv)
				break
		holder.queue_free()
	check(counts[true] < counts[false] and counts[true] > 0, "lite verts %d < full verts %d" % [counts[true], counts[false]])
	print("DECOR_WAVE2 full pieces=%d lite pieces=%d full strands=%d lite strands=%d full verts=%d lite verts=%d kinds=%d" % [full.size(), lite.size(), bf.size(), bl.size(), counts[false], counts[true], kinds.size()])
	print("DECOR_WAVE2_%s checks=%d failures=%d" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	quit(0 if failures == 0 else 1)
