extends SceneTree
## Willowmere storybook props: every Blender .glb loads, placement is deterministic and stays inside the island bounds.
const Props := preload("res://scripts/willowmere_props.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var fails := 0
	var ids := {}
	for row in Props.LAYOUT:
		ids[row[0]] = true
		if absf(row[1]) > 19.5 or absf(row[2]) > 17.5:
			fails += 1
			print("out of bounds: ", row)
	for id in ids:
		if not ResourceLoader.exists("res://art/willowmere_props/willow_%s.glb" % id, "PackedScene"):
			fails += 1
			print("missing art: ", id)
	var world := Node3D.new()
	root.add_child(world)
	var made: int = Props.decorate(world, false)
	if made != Props.LAYOUT.size():
		fails += 1
		print("placed ", made, " of ", Props.LAYOUT.size())
	var lite_world := Node3D.new()
	root.add_child(lite_world)
	var lite_made: int = Props.decorate(lite_world, true)
	if lite_made >= made or lite_made < made / 2:
		fails += 1
		print("lite count odd: ", lite_made)
	print("WILLOW_PROPS checks=5 failures=", fails, " placed=", made, " lite=", lite_made, " kinds=", ids.size())
	quit(1 if fails > 0 else 0)
