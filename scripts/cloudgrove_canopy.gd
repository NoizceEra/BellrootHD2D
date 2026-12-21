extends RefCounted
## Majestic Cloudgrove: the islands sit in the Great Tree's branches. Organic grass-and-rock lobes break each straight edge,
## vines drape over it, giant bark limbs and foliage fill the void underneath, small islets and paper sky-lanterns drift around,
## and soft god rays fall on the grand islands. All visual only (no colliders), batched into a few MultiMeshes.
## Blender sources: tools/build_cloudgrove_canopy.py, tools/build_cloudgrove_yards.py.
const Kit := preload("res://scripts/lebellia_environment.gd")
const CENTRE := Vector3(30, 0, -170)
const CANOPY := "res://art/cloudgrove_canopy/canopy_%s.glb"
const YARDS := "res://art/cloudgrove_yards/yard_%s.glb"
const PROPS := "res://art/cloudgrove_props/cloud_%s.glb"
## ISLES indices (see cloudgrove.gd): scholar district and the grand islands.
const SCHOLAR := [12, 13, 14, 15, 16, 17, 18, 19]
const MIX := [8, 20, 21, 26, 27, 28, 29]
const ROYAL := 24
const HARBOR := 22
const GARDENS := 23
const RAY_ISLES := [12, 15, 19, 22, 23, 24, 25, 8, 10]
var cloud: Object
var lite := false
var rng := RandomNumberGenerator.new()
var batches := {}
var isles: Array = []
var shape = null
var blockers: Array = []
var islets: Array = []
var stats := {"instances": 0, "kinds": 0}

static func decorate(world: Node3D, is_lite: bool) -> Dictionary:
	var d = load("res://scripts/cloudgrove_canopy.gd").new()
	d.lite = is_lite
	return d.run(world)

func run(world: Node3D) -> Dictionary:
	cloud = load("res://scripts/cloudgrove.gd")
	shape = load("res://scripts/cloudgrove_shape.gd")
	rng.seed = 24681
	isles = cloud.ISLES
	for r in cloud.ISLES:
		blockers.append(r)
	for r in cloud.WILDS:
		blockers.append(r)
	for r in cloud.BRIDGES:
		blockers.append(r)
	_edges()
	_underside()
	_islets()
	_lanterns()
	_yards()
	var group := Node3D.new()
	group.name = "CloudgroveCanopy"
	world.add_child(group)
	_flush(group)
	_rays(group)
	return stats

# ---- batching -------------------------------------------------------------------------------------------------------
func _add(path: String, at: Vector3, yaw: float, scale: float) -> void:
	if not batches.has(path):
		batches[path] = []
	batches[path].append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale), CENTRE + at))

func _flush(group: Node3D) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = Kit.SHADER
	for path in batches:
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		var inst := scene.instantiate()
		var found := inst.find_children("*", "MeshInstance3D", true, false)
		if found.is_empty():
			inst.free()
			continue
		var src := found[0] as MeshInstance3D
		var mesh := src.mesh
		var local := src.transform
		inst.free()
		var list: Array = batches[path]
		# Draw-call ratchet (QA 2026-12-21): canopy batches sat at the
		# origin with no range cull and drew from anywhere. Recentring
		# on the batch centroid + 58 m/spread cull (patch convention)
		# keeps every instance's world transform identical.
		var centre := Vector3.ZERO
		for t in list:
			centre += (t as Transform3D).origin
		centre /= maxf(1.0, float(list.size()))
		var spread := 0.0
		for t in list:
			spread = maxf(spread, Vector2(t.origin.x - centre.x, t.origin.z - centre.z).length())
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			var t: Transform3D = list[i] * local
			t.origin -= centre
			mm.set_instance_transform(i, t)
		var node := MultiMeshInstance3D.new()
		node.name = "Canopy_" + path.get_file().get_basename()
		node.position = centre
		node.multimesh = mm
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = 58.0 + ceilf(spread)
		node.visibility_range_end_margin = 6.0
		group.add_child(node)
		stats.instances += list.size()
		stats.kinds += 1

# ---- helpers --------------------------------------------------------------------------------------------------------
func _blocked(p: Vector2, margin: float) -> bool:
	if shape.has_extra(p) or shape.has_extra(p + Vector2(margin, 0)) or shape.has_extra(p - Vector2(margin, 0)) or shape.has_extra(p + Vector2(0, margin)) or shape.has_extra(p - Vector2(0, margin)):
		return true
	for r in blockers:
		if (r as Rect2).grow(margin).has_point(p):
			return true
	return false

## Points along an island's perimeter: position, outward normal, yaw along the edge.
func _perimeter(r: Rect2, step: float) -> Array:
	var idx := isles.find(r)
	if idx >= 0:
		var pts: Array = shape.samples(idx, step, rng)
		if not pts.is_empty():
			return pts
	return []

# ---- the pieces -----------------------------------------------------------------------------------------------------
func _edges() -> void:
	var step := 5.6 if lite else 4.2
	for r in isles:
		for p in _perimeter(r, step):
			var pos: Vector2 = p[0]
			var n: Vector2 = p[1]
			if _blocked(pos + n * 1.4, 0.2):
				continue
			var o := rng.randf_range(0.25, 0.8)
			_add(CANOPY % "edge_lobe", Vector3(pos.x + n.x * o, 0.0, pos.y + n.y * o), rng.randf_range(0, TAU), rng.randf_range(0.85, 1.35))
		# vines draped over the lip
		for p in _perimeter(r, 6.5 if not lite else 9.0):
			var pos2: Vector2 = p[0]
			var n2: Vector2 = p[1]
			if _blocked(pos2 + n2 * 1.0, 0.2):
				continue
			_add("res://art/cloudgrove_canopy/canopy_vine.glb", Vector3(pos2.x + n2.x * 0.35, -0.12, pos2.y + n2.y * 0.35), rng.randf_range(0, TAU), rng.randf_range(0.9, 1.4))
		# crystal clusters on the outline
		var pts: Array = _perimeter(r, 14.0)
		for p3 in pts:
			if rng.randf() < (0.3 if lite else 0.55):
				var pos3: Vector2 = p3[0]
				var n3: Vector2 = p3[1]
				if not _blocked(pos3 + n3 * 1.8, 0.2):
					_add("res://art/cloudgrove_canopy/canopy_crystal_cluster.glb", Vector3(pos3.x + n3.x * 0.4, 0.0, pos3.y + n3.y * 0.4), rng.randf_range(0, TAU), rng.randf_range(0.9, 1.4))
	# canopy peeking over the lips
	for r in isles:
		for k in (1 if lite else 2):
			var per := _perimeter(r, 9.0)
			if per.is_empty():
				continue
			var p2: Array = per[rng.randi() % per.size()]
			var pos3: Vector2 = p2[0] + p2[1] * rng.randf_range(3.0, 6.0)
			if not _blocked(pos3, 2.5):
				_add("res://art/cloudgrove_canopy/canopy_foliage.glb", Vector3(pos3.x, rng.randf_range(-2.2, -1.0), pos3.y), rng.randf_range(0, TAU), rng.randf_range(0.8, 1.4))

func _underside() -> void:
	var limbs := 14 if lite else 30
	var ends := []
	for i in limbs:
		var at := Vector3(rng.randf_range(-75, 290), rng.randf_range(-13.0, -8.6), rng.randf_range(-85, 56))
		var yaw := rng.randf_range(0, TAU)
		var k := rng.randf_range(1.3, 2.1)
		_add("res://art/cloudgrove_canopy/canopy_limb.glb", at, yaw, k)
		ends.append(at + Vector3(sin(yaw), 0, cos(yaw)) * 6.0 * k)
		ends.append(at - Vector3(sin(yaw), 0, cos(yaw)) * 6.0 * k)
	for e in ends:
		if rng.randf() < (0.5 if lite else 0.8):
			_add("res://art/cloudgrove_canopy/canopy_foliage.glb", e + Vector3(0, rng.randf_range(0.2, 1.0), 0), rng.randf_range(0, TAU), rng.randf_range(1.4, 2.6))
	for i in (14 if lite else 34):
		_add("res://art/cloudgrove_canopy/canopy_foliage.glb", Vector3(rng.randf_range(-75, 290), rng.randf_range(-12.0, -6.5), rng.randf_range(-85, 56)), rng.randf_range(0, TAU), rng.randf_range(1.6, 3.0))

func _islets() -> void:
	for r in isles:
		for k in (1 if lite else 2):
			var per := _perimeter(r, 12.0)
			if per.is_empty():
				continue
			var p: Array = per[rng.randi() % per.size()]
			var pos: Vector2 = p[0] + p[1] * rng.randf_range(7.0, 16.0)
			if _blocked(pos, 5.0):
				continue
			var clear := true
			for q in islets:
				if (q as Vector2).distance_to(pos) < 7.0:
					clear = false
			if not clear:
				continue
			islets.append(pos)
			_add("res://art/cloudgrove_canopy/canopy_islet.glb", Vector3(pos.x, rng.randf_range(-3.6, 0.3), pos.y), rng.randf_range(0, TAU), rng.randf_range(0.8, 1.5))

func _lanterns() -> void:
	for idx in RAY_ISLES:
		var r: Rect2 = isles[idx]
		for k in (3 if lite else 6):
			var c := r.get_center()
			_add("res://art/cloudgrove_canopy/canopy_sky_lantern.glb", Vector3(c.x + rng.randf_range(-r.size.x * 0.6, r.size.x * 0.6), rng.randf_range(3.6, 7.0), c.y + rng.randf_range(-r.size.y * 0.7, r.size.y * 0.5)), rng.randf_range(0, TAU), rng.randf_range(0.5, 0.75))

func _slot(r: Rect2, kind: String, dx: float, dz_from_bottom: float, scale: float, path: String = YARDS) -> void:
	var pos := Vector2(r.get_center().x + dx, r.end.y - dz_from_bottom)
	if not r.grow(-1.2).has_point(pos) or not cloud.walkable(CENTRE.x + pos.x, CENTRE.z + pos.y):
		return
	for b in cloud.BRIDGES:
		if (b as Rect2).grow(1.0).has_point(pos):
			return
	_add(path % kind, Vector3(pos.x, 0.0, pos.y), rng.randf_range(-0.3, 0.3), scale)

func _yards() -> void:
	for n in SCHOLAR.size():
		var r: Rect2 = isles[SCHOLAR[n]]
		match n % 3:
			0:
				for s in [-1.0, 1.0]:
					_slot(r, "armillary", s * 4.8, 2.4, 1.0)
					_slot(r, "topiary", s * 6.9, 2.0, 1.0)
			1:
				for s in [-1.0, 1.0]:
					_slot(r, "sundial", s * 5.0, 2.4, 1.0)
					_slot(r, "topiary", s * 7.0, 2.0, 1.1)
			_:
				for s in [-1.0, 1.0]:
					_slot(r, "obelisk", s * 4.8, 2.3, 1.0)
					_slot(r, "scroll_stand", s * 6.8, 2.0, 1.0)
		_corners(r)
	for i in MIX:
		var r2: Rect2 = isles[i]
		for s in [-1.0, 1.0]:
			_slot(r2, "armillary" if i % 2 == 0 else "obelisk", s * 5.2, 2.4, 0.95)
			_slot(r2, "topiary", s * 7.6, 2.0, 1.0)
		_corners(r2)
	var roy: Rect2 = isles[ROYAL]
	for s in [-1.0, 1.0]:
		_slot(roy, "royal_banner", s * 9.2, 5.2, 1.0)
		_slot(roy, "brazier", s * 4.6, 2.2, 1.1)
		_slot(roy, "star_arch", s * 7.2, 2.2, 1.0)
	_corners(roy)
	var har: Rect2 = isles[HARBOR]
	for dx in [-9.0, -6.6, 6.6, 9.0]:
		_slot(har, "mooring_post", dx, 1.6, 1.0)
	_slot(har, "brazier", -4.2, 2.2, 1.0)
	_slot(har, "brazier", 4.2, 2.2, 1.0)
	_corners(har)
	var gar: Rect2 = isles[GARDENS]
	for dx in [-9.0, -6.2, 6.2, 9.0]:
		_slot(gar, "topiary", dx, 2.0, 1.1)
	_slot(gar, "star_arch", -3.8, 2.3, 1.0)
	_slot(gar, "star_arch", 3.8, 2.3, 1.0)
	_corners(gar)

func _corners(r: Rect2) -> void:
	for c in [Vector2(r.position.x + 1.7, r.position.y + 1.7), Vector2(r.end.x - 1.7, r.position.y + 1.7), Vector2(r.position.x + 1.7, r.end.y - 1.7), Vector2(r.end.x - 1.7, r.end.y - 1.7)]:
		var skip := false
		for b in cloud.BRIDGES:
			if (b as Rect2).grow(1.2).has_point(c):
				skip = true
		if not cloud.walkable(CENTRE.x + c.x, CENTRE.z + c.y):
			skip = true
		if not skip and rng.randf() < (0.5 if lite else 0.85):
			_add(PROPS % ("puff_bush" if rng.randf() < 0.6 else "seed_pods"), Vector3(c.x, 0.0, c.y), rng.randf_range(0, TAU), 1.3)

# ---- god rays -------------------------------------------------------------------------------------------------------
func _rays(group: Node3D) -> void:
	if lite:
		return
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(1.0, 0.92, 0.68, 0.045)
	m.no_depth_test = false
	for idx in RAY_ISLES:
		var r: Rect2 = isles[idx]
		var c := r.get_center()
		for k in 2:
			var cone := CylinderMesh.new()
			cone.top_radius = 0.4
			cone.bottom_radius = rng.randf_range(3.0, 5.0)
			cone.height = 18.0
			cone.radial_segments = 16
			cone.rings = 1
			var node := MeshInstance3D.new()
			node.name = "GodRay"
			node.mesh = cone
			node.material_override = m
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.visibility_range_end = 90.0
			node.position = CENTRE + Vector3(c.x + rng.randf_range(-r.size.x * 0.3, r.size.x * 0.3) + 3.0, 8.0, c.y + rng.randf_range(-r.size.y * 0.3, r.size.y * 0.2) - 2.0)
			node.rotation_degrees = Vector3(0, 0, -14)
			group.add_child(node)
