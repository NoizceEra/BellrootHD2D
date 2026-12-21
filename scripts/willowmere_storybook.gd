extends RefCounted
## Cozy storybook dressing for Willowmere's Reedgate: pastel wildflower drifts, little toadstools, and paper-lantern posts
## along the inner edge bands (clear of the fenced walkways at x=+-20 and z=+-18). Four MultiMeshes, no colliders, no lights.
const CENTRE := Vector3(-100, 0, -75)
const PASTEL := [Color("f2b8c6"), Color("f6dc8a"), Color("bfc4f0"), Color("ffd3a8"), Color("cfe8b5"), Color("ffffff")]
const LANTERN := [Color("ffd98a"), Color("ffb98a"), Color("f3e29a")]

static func decorate(world: Node, lite: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7717
	var flowers := _multi(SphereMesh.new(), true)
	(flowers.mesh as SphereMesh).radius = 0.085
	(flowers.mesh as SphereMesh).height = 0.12
	(flowers.mesh as SphereMesh).radial_segments = 6
	(flowers.mesh as SphereMesh).rings = 3
	var stems := _multi(BoxMesh.new(), true)
	(stems.mesh as BoxMesh).size = Vector3(0.03, 0.26, 0.03)
	var caps := _multi(SphereMesh.new(), true)
	(caps.mesh as SphereMesh).radius = 0.11
	(caps.mesh as SphereMesh).height = 0.12
	(caps.mesh as SphereMesh).radial_segments = 8
	(caps.mesh as SphereMesh).rings = 3
	var posts := _multi(CylinderMesh.new(), true)
	(posts.mesh as CylinderMesh).top_radius = 0.035
	(posts.mesh as CylinderMesh).bottom_radius = 0.05
	(posts.mesh as CylinderMesh).height = 1.5
	var globes := _multi(SphereMesh.new(), true)
	(globes.mesh as SphereMesh).radius = 0.17
	(globes.mesh as SphereMesh).height = 0.3
	var nf := 70 if lite else 150
	var nc := 18 if lite else 40
	var nl := 8 if lite else 16
	flowers.instance_count = nf
	stems.instance_count = nf
	caps.instance_count = nc
	posts.instance_count = nl
	globes.instance_count = nl
	for i in nf:
		var at := _edge_point(rng)
		var h := rng.randf_range(0.8, 1.25)
		stems.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(1, h, 1)), at + Vector3(0, 0.13 * h, 0)))
		stems.set_instance_color(i, Color("6d9a52"))
		flowers.set_instance_transform(i, Transform3D(Basis.IDENTITY, at + Vector3(0, 0.27 * h, 0)))
		flowers.set_instance_color(i, PASTEL[rng.randi() % PASTEL.size()])
	for i in nc:
		var at := _edge_point(rng)
		caps.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * rng.randf_range(0.8, 1.4)), at + Vector3(0, 0.07, 0)))
		caps.set_instance_color(i, [Color("d9685a"), Color("e8a05a"), Color("c98ad0")][rng.randi() % 3])
	for i in nl:
		var at := _edge_point(rng, true)
		posts.set_instance_transform(i, Transform3D(Basis.IDENTITY, at + Vector3(0, 0.75, 0)))
		posts.set_instance_color(i, Color("7a5638"))
		globes.set_instance_transform(i, Transform3D(Basis.IDENTITY, at + Vector3(0, 1.62, 0)))
		globes.set_instance_color(i, LANTERN[i % LANTERN.size()])
	for pair in [[flowers, false], [stems, false], [caps, false], [posts, false], [globes, true]]:
		# Draw-call ratchet (QA 2026-12-21): batches sat at the origin
		# with no range cull. Instances are CENTRE-local (see
		# _edge_point); node on CENTRE + 58 m/spread cull (spread
		# <= 26 m to the farthest edge band) keeps world transforms
		# identical and stops far regions paying the draws.
		var node := MultiMeshInstance3D.new()
		node.position = CENTRE
		node.visibility_range_end = 58.0 + 26.0
		node.visibility_range_end_margin = 6.0
		node.multimesh = pair[0]
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 1.0
		if pair[1]:
			m.emission_enabled = true
			m.emission = Color("ffcf7a")
			m.emission_energy_multiplier = 1.4
		node.material_override = m
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(node)

static func _multi(mesh: Mesh, colors: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colors
	mm.mesh = mesh
	return mm

## A point in the inner edge bands, kept off the fenced walkways. Lantern posts stay a little further in from the fence.
static func _edge_point(rng: RandomNumberGenerator, wide: bool = false) -> Vector3:
	var inset := rng.randf_range(0.9, 2.6) if not wide else rng.randf_range(1.6, 2.4)
	var along := rng.randf_range(-16.0, 16.0)
	var pick := rng.randi() % 4
	match pick:
		0: return Vector3(-19.0 + inset, 0, along)
		1: return Vector3(19.0 - inset, 0, along)
		2: return Vector3(along, 0, -17.0 + inset)
		_: return Vector3(along, 0, 17.0 - inset)
