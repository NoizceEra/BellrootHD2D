extends RefCounted
## Chimecross's inhabited core has a low stone boundary, not a new world boundary.
## Open gates preserve independent routes to the orchard bridge and outer paths.

## A walkable east-bank lane separates the wall from the waystone and river.
const EAST := 4.1
const BOUNDS := Rect2(-20.7, -16.4, EAST + 20.7, 30.4)
const GATES := {
	"orchard": Vector3(EAST, 0.0, 0.75),
	"west": Vector3(-20.7, 0.0, 1.2),
	"north": Vector3(-8.1, 0.0, -16.4),
	"south": Vector3(-8.1, 0.0, 14.0),
}
const THICKNESS := 0.70
const GROUP := &"chimecross_wall"

static func build(world: Node) -> void:
	var mesh_batches := {}
	# The camera faces north from the south; keep the foreground walls lower.
	_side(world, mesh_batches, Vector3(-20.7, 0, -16.4), Vector3(EAST, 0, -16.4), GATES.north, 3.5, 1.17, "Rimeshelf Gate")
	_side(world, mesh_batches, Vector3(-20.7, 0, 14.0), Vector3(EAST, 0, 14.0), GATES.south, 3.5, 0.86, "Roots Gate")
	_side(world, mesh_batches, Vector3(-20.7, 0, -16.4), Vector3(-20.7, 0, 14.0), GATES.west, 3.2, 1.02, "Westbank Gate")
	# The stone approach joins the existing bridge at z=1.2; the river channel
	# and its own collision stay completely untouched, even beside the bridge.
	_side(world, mesh_batches, Vector3(EAST, 0, -16.4), Vector3(EAST, 0, 14.0), GATES.orchard, 4.7, 0.98, "Orchard Gate")
	for x: float in [BOUNDS.position.x, BOUNDS.end.x]:
		for z: float in [BOUNDS.position.y, BOUNDS.end.y]:
			var corner := Vector3(x, 0.0, z)
			_block(mesh_batches, "stone", corner + Vector3.UP * 0.64, Vector3(1.04, 1.28, 1.04), Vector3.RIGHT)
			_block(mesh_batches, "cobble", corner + Vector3.UP * 1.30, Vector3(1.16, 0.16, 1.16), Vector3.RIGHT)
	_flush(world, mesh_batches)

static func _side(world: Node, batches: Dictionary, a: Vector3, b: Vector3, gate: Vector3, width: float, height: float, title: String) -> void:
	var tangent := a.direction_to(b)
	var half := tangent * (width * 0.5)
	_span(world, batches, a, gate - half, tangent, height)
	_span(world, batches, gate + half, b, tangent, height)
	_gate(world, batches, gate, tangent, width, title)

static func _span(world: Node, batches: Dictionary, a: Vector3, b: Vector3, tangent: Vector3, height: float) -> void:
	var length := a.distance_to(b)
	var depth_axis := tangent.cross(Vector3.UP)
	var mid := a.lerp(b, 0.5)
	_block(batches, "cobble", mid + Vector3.UP * 0.10, Vector3(length, 0.22, THICKNESS + 0.18), tangent)
	_block(batches, "stone", mid + Vector3.UP * (height * 0.5), Vector3(length, height, THICKNESS), tangent)
	_wall_collider(world, mid + Vector3.UP * 0.62, length, 1.24, THICKNESS + 0.13, tangent)
	var caps := maxi(1, int(ceil(length / 1.37)))
	var step := length / caps
	for i in caps:
		var center := a + tangent * ((i + 0.5) * step)
		var varied := 0.025 if i % 3 == 0 else 0.0
		_block(batches, "cobble", center + Vector3.UP * (height + 0.06 + varied), Vector3(step - 0.045, 0.15, THICKNESS + 0.21), tangent)
		if i % 3 == 1:
			for side: float in [-1.0, 1.0]:
				var seam := center + depth_axis * (side * (THICKNESS * 0.5 + 0.012))
				_block(batches, "leaf", seam + Vector3.UP * 0.29, Vector3(0.30, 0.10, 0.05), tangent)
				_block(batches, "leaf", seam + tangent * 0.13 + Vector3.UP * 0.39, Vector3(0.16, 0.12, 0.05), tangent)
		if i % 5 == 2:
			_block(batches, "stone", center + Vector3.UP * (height * 0.55), Vector3(0.34, height * 1.1, THICKNESS + 0.24), tangent)

static func _gate(world: Node, batches: Dictionary, center: Vector3, tangent: Vector3, width: float, title: String) -> void:
	var normal := tangent.cross(Vector3.UP)
	var half := width * 0.5
	for side: float in [-1.0, 1.0]:
		var pillar := center + tangent * (side * (half + 0.31))
		_block(batches, "cobble", pillar + Vector3.UP * 0.17, Vector3(0.77, 0.34, 1.00), tangent)
		_block(batches, "stone", pillar + Vector3.UP * 0.80, Vector3(0.63, 1.45, 0.86), tangent)
		_wall_collider(world, pillar + Vector3.UP * 0.74, 0.63, 1.48, 0.91, tangent)
		_block(batches, "wood", pillar + Vector3.UP * 1.91, Vector3(0.32, 1.04, 0.51), tangent)
		_block(batches, "cobble", pillar + Vector3.UP * 1.48, Vector3(0.75, 0.16, 1.02), tangent)
		_block(batches, "window", pillar + normal * 0.40 + Vector3.UP * 1.82, Vector3(0.21, 0.30, 0.14), tangent)
		_block(batches, "wood", pillar + normal * 0.40 + Vector3.UP * 2.00, Vector3(0.31, 0.10, 0.23), tangent)
	_block(batches, "wood", center + Vector3.UP * 2.45, Vector3(width + 1.1, 0.23, 0.56), tangent)
	_block(batches, "roof_blue", center + Vector3.UP * 2.61, Vector3(width + 1.24, 0.13, 0.79), tangent)
	_block(batches, "cobble", center + Vector3.UP * 0.018, Vector3(width, 0.045, 1.26), tangent)
	# Short copper slabs echo a town bell without hanging low enough to read as a door.
	_block(batches, "wood", center + Vector3.UP * 2.31, Vector3(0.53, 0.15, 0.26), tangent)
	_block(batches, "metal", center + Vector3.UP * 2.28, Vector3(0.30, 0.16, 0.27), tangent)
	_block(batches, "metal", center + Vector3.UP * 2.19, Vector3(0.41, 0.08, 0.34), tangent)
	var badge := Label3D.new()
	badge.font = preload("res://art/fonts/Briarhand-Bold.ttf")
	badge.position = center + Vector3.UP * 2.98
	badge.text = title
	badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	badge.font_size = 24
	badge.outline_size = 8
	badge.pixel_size = 0.0050
	badge.modulate = Color("f4d19a")
	badge.visibility_range_end = 11.0
	badge.visibility_range_end_margin = 3.0
	world.add_child(badge)

static func _wall_collider(world: Node, at: Vector3, length: float, height: float, depth: float, tangent: Vector3) -> void:
	var size := Vector3(length, height, depth) if absf(tangent.x) > 0.5 else Vector3(depth, height, length)
	var collider: StaticBody3D = world._collider(at, size)
	collider.add_to_group(GROUP)

static func _block(batches: Dictionary, material: String, at: Vector3, size: Vector3, tangent: Vector3) -> void:
	if not batches.has(material):
		batches[material] = []
	var depth_axis := tangent.cross(Vector3.UP)
	batches[material].append(Transform3D(Basis(tangent * size.x, Vector3.UP * size.y, depth_axis * size.z), at))

static func _flush(world: Node, batches: Dictionary) -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("bd8044")
	metal.metallic = 0.16
	metal.roughness = 0.76
	var root := Node3D.new()
	root.name = "ChimecrossWalls"
	world.add_child(root)
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE
	# One MultiMesh per material, so the detail does not create hundreds of draw calls.
	# Draw-call ratchet (placement 2026-12-19): these batches cast shadows
	# (stone wall, kept) but sat at the origin with no range cull, so every
	# material batch drew + entered every shadow split from anywhere in the
	# world. Recentring on the wall bounds and culling at 58 m + spread
	# (the lebellia/cloudgrove patch convention) keeps the nearest wall
	# visible to the standard 58 m; instance world transforms unchanged.
	var centre := Vector3(BOUNDS.get_center().x, 0.0, BOUNDS.get_center().y)
	var spread := BOUNDS.size.length() * 0.5
	for key: String in batches:
		var transforms: Array = batches[key]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = cube
		multimesh.instance_count = transforms.size()
		for i in transforms.size():
			var t: Transform3D = transforms[i]
			t.origin -= centre
			multimesh.set_instance_transform(i, t)
		var mesh := MultiMeshInstance3D.new()
		mesh.name = "Wall_%s" % key
		mesh.position = centre
		mesh.multimesh = multimesh
		mesh.material_override = metal if key == "metal" else world.mats[key]
		# Detail batches (leaf seams, glow panes, metal caps) are
		# sub-0.5 m trim: their shadows are invisible at authored
		# camera distance but each batch still entered every PSSM
		# split. Structural batches (stone/cobble/wood/roof) cast.
		if key in ["leaf", "window", "metal"]:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.visibility_range_end = 58.0 + ceilf(spread)
		mesh.visibility_range_end_margin = 6.0
		mesh.custom_aabb = AABB(Vector3(-BOUNDS.size.x * 0.5, -1.0, -BOUNDS.size.y * 0.5),
			Vector3(BOUNDS.size.x, 4.0, BOUNDS.size.y))
		root.add_child(mesh)
