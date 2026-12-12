extends SceneTree
const Refuge=preload("res://scripts/underroot/refuge.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	for lite in [false,true]:
		var n:=Refuge.build(lite)
		root.add_child(n)
		await physics_frame
		await physics_frame
		check("3 landmarks",Refuge.SERVICES.size()==3)
		check("mesh budget",n.find_children("*","MeshInstance3D",true,false).size()<=180)
		check("point light budget",n.find_children("*","OmniLight3D",true,false).size()==(0 if lite else 8))
		var space:=n.get_world_3d().direct_space_state
		for i in 101:
			var p:=Refuge.START.lerp(Refuge.END,i/100.0)
			var q:=PhysicsPointQueryParameters3D.new()
			q.position=p
			check("central path",space.intersect_point(q).is_empty())
			check("floor",not space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP,p-Vector3.UP)).is_empty())
		for id in Refuge.SERVICES:
			var a:Vector3=Refuge.SERVICES[id]
			var q:=PhysicsPointQueryParameters3D.new()
			q.position=a+Vector3(0,.65,1)
			check("service approach "+id,space.intersect_point(q).is_empty())
			q.position=a+Vector3(0,1,-2.2)
			if id in ["rest_hall","archive"]:
				check("open room "+id,space.intersect_point(q).is_empty())
				for wall in [Vector3(2.9,1,-2.2),Vector3(-2.9,1,-2.2),Vector3(0,1,-4.05)]:
					q.position=a+wall
					check("solid room wall "+id,not space.intersect_point(q).is_empty())
			else:check("solid building "+id,not space.intersect_point(q).is_empty())
		for id in Refuge.SERVICES:
			var label:=n.get_node_or_null("Landmark_"+id) as Label3D
			check("distinct readable service sign "+id,is_instance_valid(label) and label.text==Refuge.SERVICE_TITLES[id] and label.font_size>=44 and label.outline_size>=9 and label.visibility_range_end==30.0 and label.no_depth_test)
		# Sweep a player-sized capsule along the actual floor through both doors,
		# from the central road to each service, and back. No point teleport
		# through a wall is counted as traversal.
		var body:=CharacterBody3D.new()
		var shape:=CapsuleShape3D.new()
		shape.radius=.30
		shape.height=1.20
		var col:=CollisionShape3D.new()
		col.shape=shape
		body.add_child(col)
		n.add_child(body)
		for id in Refuge.SERVICE_POINTS:
			var target:Vector3=Refuge.SERVICE_POINTS[id]+Vector3.UP*.65
			var start:=Vector3(target.x,.65,0)
			body.global_position=start
			await physics_frame
			check("capsule enters "+id,body.move_and_collide(target-start)==null and body.global_position.distance_to(target)<.03)
			check("capsule exits "+id,body.move_and_collide(start-target)==null and body.global_position.distance_to(start)<.03)
		print("REFUGE_PROFILE lite=%s meshes=%d lights=%d" % [str(lite),n.find_children("*","MeshInstance3D",true,false).size(),n.find_children("*","OmniLight3D",true,false).size()])
		n.queue_free()
		await process_frame
		await physics_frame
	print("UNDERROOT_REFUGE: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
