extends RefCounted
## Places the Cloudgrove story kit (art/models/cloudgrove_story, docs/CLOUDGROVE_STORY_KIT.md)
## on island north rims (away from the camera line and bridge mouths).
## One MeshInstance3D per prop, no collision, no lights, vertex-colour shader material.
const Env := preload("res://scripts/lebellia_environment.gd")
const KIT := "res://art/models/cloudgrove_story/"
## [kind, local x, local z, yaw] relative to Cloudgrove CENTRE; islands per cloudgrove.gd ISLES.
const PLAN := [
	["sky_ferry_dock", -4.0, 12.0, 0.1],       # landing
	["sky_lantern_post", 4.5, 12.0, -0.2],     # landing
	["seal_stamp_desk", -11.0, -12.0, 0.0],    # market
	["tie_free_banner_post", -7.0, -12.5, 0.15], # market
	["feather_post_box", 11.0, -12.0, -0.1],   # market
	["owl_perch_cluster", -33.0, -12.0, 0.2],  # Netters' Rest village
	["archive_roost_shelf", -23.0, -12.0, -0.15], # village
	["chorling_cloud_perch", 23.0, -12.0, 0.0], # wind garden
	["wind_sail_cart", 33.0, -12.0, -0.3],     # wind garden
	["cloud_anchor_rock", 45.0, -9.0, 0.2],    # Cloudbell Overlook
	["skyway_pylon", 55.0, -9.0, -0.1],        # Cloudbell Overlook
	["rope_bridge_anchor", 77.0, -9.0, 0.0],   # Driftglass Quay
]
const SCALE := 1.15

static func dress(parent: Node3D, center: Vector3, _bridges: Array, lite: bool) -> void:
	var host := Node3D.new()
	host.name = "CloudgroveStoryProps"
	host.set_meta("cloudgrove_story_props", true)
	parent.add_child(host)
	if Env.material == null:
		Env.material = ShaderMaterial.new()
		Env.material.shader = Env.SHADER
	var n := 0
	for row in PLAN:
		n += 1
		if lite and (n - 1) % 2 != 0:
			continue
		var path: String = KIT + row[0] + ".glb"
		if not ResourceLoader.exists(path, "PackedScene"):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var inst := scene.instantiate()
		var mi := _first_mesh(inst)
		if mi == null:
			inst.free()
			continue
		var node := MeshInstance3D.new()
		node.name = "Story_" + row[0]
		node.mesh = mi.mesh
		node.material_override = Env.material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Draw-call ratchet: same 58 m range cull as scenery.landmark /
		# lebellia_environment.prop; story props are local dressing and
		# must not draw from across the map.
		node.visibility_range_end = 58.0
		node.visibility_range_end_margin = 6.0
		node.position = center + Vector3(row[1], 0.0, row[2])
		node.rotation.y = row[3]
		node.scale = Vector3.ONE * SCALE
		node.set_meta("cloudgrove_story_kind", row[0])
		host.add_child(node)
		inst.free()

static func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var m := _first_mesh(c)
		if m != null:
			return m
	return null
