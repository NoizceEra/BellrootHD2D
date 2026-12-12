extends SceneTree
## Candidate export only. Real authored static collision boxes and portal clearances.
const R=preload("res://scripts/underroot/routes.gd")
var failures:=0
var checks:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func quantized_vec(v:Vector3)->Array:
	return [snappedf(v.x,.001),snappedf(v.y,.001),snappedf(v.z,.001)]
func _run()->void:
	var dest:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if dest.is_empty() or not DirAccess.dir_exists_absolute(dest):quit(2);return
	var profiles:Dictionary={}
	for lite in [false,true]:
		var regions:Dictionary={}
		for id in R.IDS:
			var n:=R.build(id,lite)
			root.add_child(n)
			await physics_frame
			await physics_frame
			var boxes:Array=[]
			for child in n.find_children("*","CollisionShape3D",true,false):
				var c:=child as CollisionShape3D
				if c.disabled or not c.get_parent() is StaticBody3D:continue
				check("supported static shape "+id,c.shape is BoxShape3D)
				if not c.shape is BoxShape3D:continue
				var t:=c.global_transform
				var size:Vector3=c.shape.size
				var ext:Vector3=(t.basis.x.abs()*size.x+t.basis.y.abs()*size.y+t.basis.z.abs()*size.z)*.5
				boxes.append({"min":quantized_vec(t.origin-ext),"max":quantized_vec(t.origin+ext)})
			var ports:Dictionary={}
			var space:=n.get_world_3d().direct_space_state
			for side in R.LINKS[id]:
				var p:=R.port(id,side)
				var q:=PhysicsShapeQueryParameters3D.new()
				var shape:=CapsuleShape3D.new()
				shape.radius=.30
				shape.height=1.20
				q.shape=shape
				q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.65)
				var clear:=space.intersect_shape(q,1).is_empty()
				var floor_hit:=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP,p-Vector3.UP))
				check("capsule arrival clear "+id+" "+side,clear)
				check("floor at port "+id+" "+side,not floor_hit.is_empty() and absf(floor_hit.position.y)<.01)
				ports[side]={"position":quantized_vec(p),"target":R.LINKS[id][side],"capsule_clear":clear}
			regions[id]={"boxes":boxes,"ports":ports,"center":quantized_vec(R.CENTERS[id])}
			check("export has static geometry "+id,boxes.size()>=5)
			print("COLLISION_EXPORT ",id," lite=",lite," boxes=",boxes.size())
			n.queue_free()
			await process_frame
			await physics_frame
		profiles["lite" if lite else "standard"]=regions
	check("collision identical across profiles",profiles.standard==profiles.lite)
	if failures==0:
		var f:=FileAccess.open(dest.path_join("underroot_collision_candidate.json"),FileAccess.WRITE)
		check("export writable",f!=null)
		if f!=null:
			f.store_string(JSON.stringify({"schema":1,"capsule":{"radius":.3,"height":1.2,"center_y":.65},"regions":profiles.standard},"  ",true)+"\n")
			f.close()
	print("COLLISION_CANDIDATE %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
