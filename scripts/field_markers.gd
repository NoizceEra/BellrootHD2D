extends RefCounted
## What stands at a field-activity spot, so each sort reads at a glance:
## a chalk board (note), a bell on a stand (puzzle), a lantern that shows
## whether it is going (weave), a cairn with a flag (trail), a war banner
## (hold) and a lamp post (talk). Plain meshes, no lights, no collision.

static var _materials := {}

static func _material(color: String, glow := 0.0) -> StandardMaterial3D:
	var id := "%s/%.1f" % [color, glow]
	if not _materials.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.roughness = 0.9
		if glow > 0.0:
			m.emission_enabled = true
			m.emission = Color(color)
			m.emission_energy_multiplier = glow
		_materials[id] = m
	return _materials[id]

static func _part(root: Node3D, mesh: PrimitiveMesh, at: Vector3, color: String, glow := 0.0) -> MeshInstance3D:
	mesh.material = _material(color, glow)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.visibility_range_end = 60.0
	root.add_child(part)
	return part

static func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

static func _round(top: float, bottom: float, height: float, sides := 10) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return mesh

static func _ball(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	return mesh

static func build(parent: Node3D, at: Vector3, kind: String, lit: bool) -> void:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.72
	ring.outer_radius = 0.84
	ring.rings = 20
	ring.ring_segments = 4
	_part(root, ring, Vector3(0, 0.05, 0), "e8d9a8" if lit else "7d776a", 0.35 if lit else 0.0)
	# A small gold diamond well above head height, so a spot shows past
	# the hero, stalls and low boughs.
	for half in [1.0, -1.0]:
		var gem := _part(root, _round(0.0, 0.2, 0.26, 4), Vector3(0, 3.0 + half * 0.13, 0), ("9fd8ff" if kind == "note" else "ffc94d") if lit else "6c6f75", 1.4 if lit else 0.0)
		if half < 0.0:
			gem.rotation.x = PI
	match kind:
		"note":
			for side in [-0.45, 0.45]:
				_part(root, _box(Vector3(0.1, 1.1, 0.1)), Vector3(side, 0.55, 0), "6a5030")
			_part(root, _box(Vector3(1.15, 0.72, 0.08)), Vector3(0, 1.15, 0), "3f4a44")
			for line in 3:
				_part(root, _box(Vector3(0.7 - line * 0.12, 0.05, 0.02)), Vector3(0, 1.32 - line * 0.17, 0.05), "e9efe6", 0.4)
			_part(root, _box(Vector3(1.3, 0.1, 0.16)), Vector3(0, 1.55, 0), "8a6a42")
		"puzzle":
			for side in [-0.4, 0.4]:
				_part(root, _box(Vector3(0.1, 1.35, 0.1)), Vector3(side, 0.67, 0), "6a5030")
			_part(root, _box(Vector3(1.0, 0.12, 0.14)), Vector3(0, 1.38, 0), "8a6a42")
			_part(root, _round(0.1, 0.3, 0.42), Vector3(0, 1.05, 0), "d9a441", 0.25)
			_part(root, _ball(0.08), Vector3(0, 0.8, 0), "8a5a22")
		"weave":
			_part(root, _round(0.22, 0.34, 0.5, 8), Vector3(0, 0.25, 0), "8d8a7e")
			_part(root, _round(0.07, 0.07, 0.6, 6), Vector3(0, 0.8, 0), "6a5030")
			_part(root, _ball(0.24), Vector3(0, 1.3, 0), "ffd36b" if lit else "4a4d52", 1.2 if lit else 0.0)
			_part(root, _round(0.02, 0.36, 0.24, 8), Vector3(0, 1.62, 0), "7a4a3a")
		"trail":
			for stone in [[0.34, 0.12], [0.24, 0.35], [0.15, 0.53]]:
				_part(root, _ball(stone[0]), Vector3(0, stone[1], 0), "9c978a").scale.y = 0.6
			_part(root, _round(0.03, 0.03, 0.8, 6), Vector3(0.1, 0.9, 0), "6a5030")
			_part(root, _box(Vector3(0.42, 0.24, 0.02)), Vector3(0.33, 1.18, 0), "e26d5a", 0.35)
		"hold":
			_part(root, _round(0.06, 0.08, 2.4, 6), Vector3(0, 1.2, 0), "4f3a28")
			_part(root, _box(Vector3(0.75, 0.9, 0.04)), Vector3(0.42, 1.85, 0), "b23a48", 0.2)
			_part(root, _ball(0.12), Vector3(0, 2.48, 0), "f4b860", 0.8)
			for i in 6:
				var turn := TAU * i / 6.0
				_part(root, _ball(0.16), Vector3(cos(turn), 0, sin(turn)) * 1.15 + Vector3(0, 0.08, 0), "77736a").scale.y = 0.7
		_:
			_part(root, _box(Vector3(0.12, 1.1, 0.12)), Vector3(0, 0.55, 0), "6a5030")
			_part(root, _ball(0.18), Vector3(0, 1.27, 0), "f4b860", 0.7)
