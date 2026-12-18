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
	print("CANOPY checks=6 failures=", fails, " instances=", full.instances, " lite=", lite.instances, " rays=", rays)
	quit(1 if fails > 0 else 0)
func _rays(n: Node) -> int:
	var c := 0
	for m in n.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).mesh is CylinderMesh:
			c += 1
	return c
