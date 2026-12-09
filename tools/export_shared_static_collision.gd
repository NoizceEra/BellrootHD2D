extends SceneTree
## Diagnostic export: all actual static boxes in the three shared maps.
## Native gates are not exported (their state is campaign-dependent).
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var main: Node3D=load("res://main.tscn").instantiate()
	root.add_child(main)
	main.region_stream.ensure("cloudgrove")
	await process_frame
	await physics_frame
	var rects: Dictionary={"chimecross":Rect2(-24,-34,58,68),"cloudgrove":Rect2(-35,-245,180,115),"reedmarsh":Rect2(110,-50,60,50)}
	var result: Dictionary={"chimecross":[],"cloudgrove":[],"reedmarsh":[]}
	var gates: Array=[]
	for gate in main.gates.values():
		gates.append(gate.barrier)
	for n in main.find_children("*","CollisionShape3D",true,false):
		var c:=n as CollisionShape3D
		if c.disabled or not c.get_parent() is StaticBody3D or c.get_parent() in gates or not c.shape is BoxShape3D:
			continue
		var p:=c.global_position
		var size:Vector3=c.shape.size
		var t:=c.global_transform
		var extent: Vector3=(t.basis.x.abs()*size.x+t.basis.y.abs()*size.y+t.basis.z.abs()*size.z)*.5
		if p.y+extent.y<=0.03 or p.y-extent.y>=1.1 or extent.x<.01 or extent.z<.01:
			continue
		var bounds:=Rect2(Vector2(p.x-extent.x,p.z-extent.z),Vector2(extent.x*2,extent.z*2))
		for map in rects:
			if rects[map].intersects(bounds):
				result[map].append({"minX":snappedf(bounds.position.x,.001),"maxX":snappedf(bounds.end.x,.001),"minZ":snappedf(bounds.position.y,.001),"maxZ":snappedf(bounds.end.y,.001)})
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/movement"))
	var path:="res://build/qa/movement/native-static"+("-lite" if "--lite" in OS.get_cmdline_user_args() else "")+".json"
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(result,"  ")+"\n")
	f.close()
	for map in result:
		print("STATIC_GEOMETRY ",map," ",result[map].size())
	quit()
