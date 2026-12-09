extends SceneTree
const Biome := preload("res://scripts/biome.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var main: Node3D = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var blockers: Array = []
	for node in main.find_children("*","CollisionShape3D",true,false):
		var shape_node := node as CollisionShape3D
		if shape_node.disabled or not shape_node.get_parent() is StaticBody3D:
			continue
		var p := shape_node.global_position
		if p.x < 106 or p.x > 174 or p.z < -54 or p.z > 4:
			continue
		var shape := shape_node.shape
		var size := Vector3.ZERO
		if shape is BoxShape3D:
			size=shape.size
		elif shape is CylinderShape3D:
			size=Vector3(shape.radius*2,shape.height,shape.radius*2)
		elif shape is SphereShape3D:
			size=Vector3.ONE*shape.radius*2
		elif shape is CapsuleShape3D:
			size=Vector3(shape.radius*2,shape.height,shape.radius*2)
		else:
			continue
		var transform := shape_node.global_transform
		var extent := (transform.basis.x.abs()*size.x+transform.basis.y.abs()*size.y+transform.basis.z.abs()*size.z)*0.5
		if extent.x<0.01 or extent.z<0.01 or extent.x>25 or extent.z>25:
			continue
		blockers.append({"minX":snappedf(p.x-extent.x,0.001),"maxX":snappedf(p.x+extent.x,0.001),"minZ":snappedf(p.z-extent.z,0.001),"maxZ":snappedf(p.z+extent.z,0.001)})
	for pond in Biome.PONDS:
		if pond.x>=110 and pond.x<=170 and pond.y>=-50 and pond.y<=0:
			blockers.append({"minX":pond.x-pond.z,"maxX":pond.x+pond.z,"minZ":pond.y-pond.z,"maxZ":pond.y+pond.z})
	var data := {"version":1,"region":"reedmarsh","spawn":{"x":136.0,"z":-38.0},"bounds":{"minX":110.5,"maxX":169.5,"minZ":-49.5,"maxZ":-0.5},"blockers":blockers}
	var out := FileAccess.open("res://multiplayer/server/reedmarsh_collision.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(data,"  ")+"\n")
	out.close()
	print("M34_REEDMARSH_COLLISION_EXPORT ",blockers.size())
	quit(0)
