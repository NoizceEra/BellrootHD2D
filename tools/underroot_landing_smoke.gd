extends SceneTree
const Landing=preload("res://scripts/underroot/landing.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func descendants(n:Node)->Array[Node]:
	var result:Array[Node]=[]
	for child in n.get_children():
		result.append(child)
		result.append_array(descendants(child))
	return result

func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	for lite in [false,true]:
		var world:=Landing.build(lite)
		root.add_child(world)
		await physics_frame
		await physics_frame
		var nodes:=descendants(world)
		var bodies:=nodes.filter(func(n):return n is StaticBody3D)
		var lights:=nodes.filter(func(n):return n is OmniLight3D)
		var meshes:=nodes.filter(func(n):return n is MeshInstance3D)
		check("5 collision bodies",bodies.size()==5)
		check("bounded meshes",meshes.size()<=200 and meshes.size()>=80)
		check("bounded lights",lights.size()==(0 if lite else 12))
		var space:=world.get_world_3d().direct_space_state
		for i in 101:
			var at:=Landing.START.lerp(Landing.END,float(i)/100)
			var q:=PhysicsPointQueryParameters3D.new()
			q.position=at
			check("clear route "+str(i),space.intersect_point(q).is_empty())
			var ray:=PhysicsRayQueryParameters3D.create(at+Vector3.UP,at-Vector3.UP*2.0)
			check("ground "+str(i),not space.intersect_ray(ray).is_empty())
		for pos in [Vector3(0,1,11.2),Vector3(0,1,-11.2),Vector3(20.2,1,0),Vector3(-20.2,1,0)]:
			var q:=PhysicsPointQueryParameters3D.new()
			q.position=pos
			check("boundary "+str(pos),not space.intersect_point(q).is_empty())
		# Swept capsule verifies body clearance, not just isolated point probes.
		var actor:=CharacterBody3D.new()
		var capsule:=CapsuleShape3D.new()
		capsule.radius=.30
		capsule.height=1.20
		var collider:=CollisionShape3D.new()
		collider.shape=capsule
		actor.add_child(collider)
		actor.position=Landing.START
		world.add_child(actor)
		await physics_frame
		await physics_frame
		check("capsule forward",actor.move_and_collide(Landing.END-Landing.START)==null)
		check("capsule arrives",actor.position.distance_to(Landing.END)<.03)
		check("capsule return",actor.move_and_collide(Landing.START-Landing.END)==null)
		check("capsule returns",actor.position.distance_to(Landing.START)<.03)
		check("capsule hits boundary",actor.move_and_collide(Vector3(-10,0,0))!=null)
		check("capsule stays inside",actor.position.x> -20.0)
		print("LANDING_PROFILE lite=%s meshes=%d lights=%d nodes=%d" % [str(lite),meshes.size(),lights.size(),nodes.size()])
		world.queue_free()
		await process_frame
		await physics_frame
	print("UNDERROOT_LANDING: %d checks, %d failures" % [checks,failures])
	quit(0 if failures==0 else 1)
