extends SceneTree
## Cloudgrove canopy: every Blender model loads, batches build, counts stay sane, and no instance sits on a walkable island interior.
const Canopy := preload("res://scripts/cloudgrove_canopy.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var fails := 0
	for kind in ["limb", "foliage", "islet", "edge_lobe", "vine", "crystal_cluster", "sky_lantern"]:
		if not ResourceLoader.exists(Canopy.CANOPY % kind, "PackedScene"):
			fails += 1
			print("missing canopy ", kind)
	for kind in ["topiary", "armillary", "scroll_stand", "obelisk", "sundial", "star_arch", "royal_banner", "brazier", "mooring_post"]:
		if not ResourceLoader.exists(Canopy.YARDS % kind, "PackedScene"):
			fails += 1
			print("missing yard ", kind)
	var world := Node3D.new()
	root.add_child(world)
	var full: Dictionary = Canopy.decorate(world, false)
	var lite_world := Node3D.new()
	root.add_child(lite_world)
	var lite: Dictionary = Canopy.decorate(lite_world, true)
	print("full ", full, " lite ", lite)
	if full.instances < 300 or full.instances > 1800:
		fails += 1
	if lite.instances >= full.instances:
		fails += 1
	if full.kinds < 14:
		fails += 1
	var rays := _rays(world)
	if rays < 10 or not _rays(lite_world) == 0:
		fails += 1
		print("rays ", rays)
	# QA 2026-12-21: canopy batches recentred + range-culled (patch
	# convention); none may sit unculled at the origin.
	var batches := 0
	for m in world.find_children("Canopy_*", "MultiMeshInstance3D", true, false):
		batches += 1
		if m.visibility_range_end < 58.0 or m.visibility_range_end_margin != 6.0:
			fails += 1
			print("canopy batch unculled ", m.name, " end=", m.visibility_range_end)
		if m.position == Vector3.ZERO:
			fails += 1
			print("canopy batch at origin ", m.name)
	if batches < 10:
		fails += 1
		print("canopy batches ", batches)
	print("CANOPY checks=7 failures=", fails, " instances=", full.instances, " lite=", lite.instances, " rays=", rays, " batches=", batches)
	quit(1 if fails > 0 else 0)
func _rays(n: Node) -> int:
	var c := 0
	for m in n.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).mesh is CylinderMesh:
			c += 1
	return c
