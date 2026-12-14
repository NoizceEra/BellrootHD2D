extends SceneTree
const Main=preload("res://main.tscn")
const Daily=preload("res://scripts/town_commons.gd")
const Lite=preload("res://scripts/lite.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
var passed:=0
var failed:=0
func check(ok:bool,message:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("COMMONS_FAIL "+message)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		push_error("Isolated QA required")
		quit(2)
		return
	var world=Main.instantiate()
	root.add_child(world)
	for id in ["chimecross","lebellia","cloudgrove","willowmere","underroot"]:
		var host:Node3D=world
		if id=="underroot":
			host=Routes.build("underroot_refuge",Lite.on())
			world.add_child(host)
		elif id!="chimecross":
			world.region_stream.ensure(id)
		await physics_frame
		await physics_frame
		var group:Node3D=host.find_child("TownCommons_"+id,true,false)
		check(is_instance_valid(group),"integrated group "+id)
		if group==null:continue
		check(group.get_child_count()==2,"two scenes "+id)
		check(group.actors.size()==(2 if Lite.on() else 4),"worker count "+id)
		check(group.find_children("*","CollisionObject3D",true,false).is_empty(),"no extra colliders "+id)
		check(group.find_children("*","Light3D",true,false).is_empty(),"no real-time lights "+id)
		check(group.find_children("*","MeshInstance3D",true,false).size()<=36,"prop budget "+id)
		# Test the actual occupied ground with native scene collision, not only coordinate metadata.
		var space=world.get_world_3d().direct_space_state
		for scene in group.get_children():
			var centre:Vector3=scene.global_position
			for x in [-1.2,-.91,0.0,.91,1.2]:
				for z in [-.6,0.0,.6]:
					var p:=centre+Vector3(x,.65,z)
					var query:=PhysicsPointQueryParameters3D.new()
					query.position=p
					query.collision_mask=1
					var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
					check(not blocked,"clear "+id+"/"+str(scene.name)+" at "+str(p))
					if id=="cloudgrove":check(Cloud.walkable(p.x,p.z),"sky ground")
		group.viewer=null
		group.tick(14400,false)
		for i in group.actors.size():
			check(group.poses[i].size()==4 and group.actors[i].texture!=null,"imported sprite "+id)
		for i in group.flags.size():check(absf(group.flags[i].rotation.z-group.flag_rotations[i])<=.091,"bounded animation "+id)
		group.tick(14400,true)
		for i in group.actors.size():check(group.actors[i].texture==group.poses[i][0],"reduced motion "+id)
		for i in group.flags.size():check(group.flags[i].rotation.z==group.flag_rotations[i],"reduced ornament "+id)
		print("TOWN_COMMONS_REGION ",id," workers=",group.actors.size()," meshes=",group.find_children("*","MeshInstance3D",true,false).size())
		if id=="underroot":host.queue_free()
		elif id!="chimecross":world.region_stream._discard(id)
		await process_frame
		if id!="chimecross":check(not is_instance_valid(group),"stream cleanup "+id)
	print("TOWN_COMMONS ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
