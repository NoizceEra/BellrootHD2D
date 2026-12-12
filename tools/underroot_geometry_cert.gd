extends SceneTree
const R=preload("res://scripts/underroot/routes.gd")
const W=preload("res://scripts/weather.gd")
const City=preload("res://scripts/lebellia.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Willow=preload("res://scripts/willowmere.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	for lite in [false,true]:
		for id in R.IDS:
			var node:=R.build(id,lite)
			root.add_child(node)
			await physics_frame
			await physics_frame
			var space:=node.get_world_3d().direct_space_state
			var centre:Vector3=R.CENTERS[id]
			check("unique region "+id,R.at(centre)==id and not City.holds(centre) and not Cloud.holds(centre) and not Willow.holds(centre))
			check("fixed weather "+id,W.of_zone(R.NAMES[id],false)==W.of_zone(R.NAMES[id],true))
			for side in R.LINKS[id]:
				var port:=R.port(id,side)
				var target:String=R.LINKS[id][side]
				check("port classified "+id+" "+side,R.at(port)==id and R.next_at(port)==target)
				var q:=PhysicsPointQueryParameters3D.new()
				q.position=port+Vector3.UP*.65
				check("clear port "+id+" "+side,space.intersect_point(q).is_empty())
				var ray:=PhysicsRayQueryParameters3D.create(port+Vector3.UP,port-Vector3.UP)
				check("port floor "+id+" "+side,not space.intersect_ray(ray).is_empty())
				if target in R.IDS:
					check("reciprocity "+id+" "+target,R.arrival(target,id).is_finite() and R.next_at(R.arrival(target,id))==id)
			if id==R.IDS[0]:
				var start:=R.port(id,"west")+Vector3.UP*.65
				var end:=R.port(id,"east")+Vector3.UP*.65
				var body:=CharacterBody3D.new()
				var shape:=CapsuleShape3D.new()
				shape.radius=.30
				shape.height=1.20
				var col:=CollisionShape3D.new()
				col.shape=shape
				body.add_child(col)
				node.add_child(body)
				body.global_position=start
				await physics_frame
				check("integrated landing capsule forward",body.move_and_collide(end-start)==null and body.global_position.distance_to(end)<.03)
				check("integrated landing capsule return",body.move_and_collide(start-end)==null and body.global_position.distance_to(start)<.03)
			node.queue_free()
			await process_frame
			await physics_frame
	print("CERTIFICATION_GEOMETRY %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
