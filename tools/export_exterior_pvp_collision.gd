extends SceneTree
## Export native static collision and verify both graphical profiles.
const E=preload("res://scripts/underroot/exterior_story.gd")
const R=preload("res://scripts/underroot/exterior_region.gd")
const W=preload("res://scripts/underroot/windgrass_story.gd")
const WR=preload("res://scripts/underroot/windgrass_region.gd")
var failures:=0
var checks:=0
func _initialize()->void:call_deferred("_run")
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;print("FAIL ",label)
func vec(v:Vector3)->Array:return [snappedf(v.x,.001),snappedf(v.y,.001),snappedf(v.z,.001)]
func _run()->void:
	var dest:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if dest.is_empty() or not DirAccess.dir_exists_absolute(dest):quit(2);return
	var profiles:Dictionary={}
	for lite in [false,true]:
		var regions:Dictionary={}
		for id:String in [W.ID]+E.ids():
			var n:Node3D=WR.build(lite) if id==W.ID else R.build(id,lite)
			var center:Vector3=W.CENTER if id==W.ID else E.center(id)
			n.position=center
			root.add_child(n)
			await physics_frame
			await physics_frame
			var boxes:Array=[]
			for child in n.find_children("*","CollisionShape3D",true,false):
				var c:=child as CollisionShape3D
				if c.disabled or not c.get_parent() is StaticBody3D:continue
				check(c.shape is BoxShape3D,"static box "+id)
				if not c.shape is BoxShape3D:continue
				var t:=c.global_transform
				var size:Vector3=c.shape.size
				var ext:Vector3=(t.basis.x.abs()*size.x+t.basis.y.abs()*size.y+t.basis.z.abs()*size.z)*.5
				boxes.append({"min":vec(t.origin-ext),"max":vec(t.origin+ext)})
			var space:=n.get_world_3d().direct_space_state
			var r:Dictionary={"arrival":[-45,0],"exit":[45,0],"previous":"great_plains_frontier"} if id==W.ID else E.region(id)
			var ports:Dictionary={}
			for side in ["arrival","exit"]:
				var pos:=center+E.vector(r[side])
				var query:=PhysicsShapeQueryParameters3D.new()
				var shape:=CapsuleShape3D.new()
				shape.radius=.3
				shape.height=1.2
				query.shape=shape
				query.transform=Transform3D(Basis.IDENTITY,pos+Vector3.UP*.65)
				var clear:=space.intersect_shape(query,1).is_empty()
				check(clear,id+" "+side)
				ports[side]=vec(pos)
			# Choose an unobstructed 6x6 rectangle outside authored trail/witness lanes.
			var arena:Array=[]
			for local_x in [-40,-32,-24,-16,-8,0,8,16,24,32,40]:
				if not arena.is_empty():break
				for local_z in [-22,-14,14,22]:
					var clear:=true
					for dx in range(-6,7):
						for dz in range(-6,7):
							var pos:=center+Vector3(local_x+dx*.5,0,local_z+dz*.5)
							var query:=PhysicsShapeQueryParameters3D.new()
							var shape:=CapsuleShape3D.new()
							shape.radius=.3
							shape.height=1.2
							query.shape=shape
							query.transform=Transform3D(Basis.IDENTITY,pos+Vector3.UP*.65)
							if not space.intersect_shape(query,1).is_empty():clear=false
					if clear:
						var arena_center:=center+Vector3(local_x,0,local_z)
						arena=[arena_center.x-3,arena_center.x+3,arena_center.z-3,arena_center.z+3]
						break
			check(arena.size()==4,id+" arena clearance")
			regions[id]={"center":vec(center),"boxes":boxes,"ports":ports,"arena":arena,"previous":r.previous}
			print("EXTERIOR_COLLISION ",id," lite=",lite," boxes=",boxes.size()," arena=",arena)
			n.queue_free()
			await process_frame
			await physics_frame
		profiles["lite" if lite else "standard"]=regions
	check(profiles.standard==profiles.lite,"static profile parity")
	if failures==0:
		var f:=FileAccess.open(dest.path_join("exterior_pvp_collision_candidate.json"),FileAccess.WRITE)
		check(f!=null,"write export")
		if f!=null:f.store_string(JSON.stringify({"schema":1,"regions":profiles.standard},"  ",true)+"\n");f.close()
	print("EXTERIOR_PVP_COLLISION ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
