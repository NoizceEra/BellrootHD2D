extends SceneTree
const Main=preload("res://main.tscn")
const W=preload("res://scripts/hinterland_waystations.gd")
const D=preload("res://scripts/hinterland_data.gd")
const S=preload("res://scripts/hinterland_sites.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const Lite=preload("res://scripts/lite.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("WAYSIDE_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	for id in W.CAMPS:
		var stream_id:String="willowmere_fen" if id=="willowmere" else id
		if id!="chimecross":world.region_stream.ensure(stream_id)
		await physics_frame
		await physics_frame
		var g:Node3D=world.find_child("HinterlandWaystations_"+id,true,false)
		check(is_instance_valid(g),"group "+id)
		if g==null:continue
		check(g.get_child_count()==3 and g.actors.size()==3,"three residents "+id)
		check(g.find_children("*","CollisionObject3D",true,false).is_empty(),"no collision change")
		check(g.find_children("*","Light3D",true,false).is_empty(),"no extra lights")
		check(g.find_children("*","MeshInstance3D",true,false).size()<=56,"budget "+id)
		var space=world.get_world_3d().direct_space_state
		var rows:Array=D.HOME if id=="chimecross" else D.SKY if id=="cloudgrove" else D.FEN
		var foes:Array=D.HOME_FOES if id=="chimecross" else D.SKY_FOES if id=="cloudgrove" else D.FEN_FOES
		for i in 3:
			var camp:Node3D=g.get_child(i)
			var local:=Vector2(camp.position.x,camp.position.z)
			check(rows[i][1].grow(-1.4).has_point(local),"district bounds "+str(camp.name))
			for row in foes:
				var at:Vector2=Vector2(row[1].x,row[1].z) if id=="chimecross" else Vector2(row[1],row[2])
				check(at.distance_to(local)>5.0,"foe clearance "+str(camp.name))
			for site in S.SITES.values():
				if site.region!=id:continue
				check(site.door.distance_to(camp.global_position)>4.0,"door clearance")
				check(site.habitat.distance_to(camp.global_position)>3.0,"habitat clearance")
			for x in [-1.1,0,1.1]:
				for z in [-.8,0,.8]:
					var query:=PhysicsPointQueryParameters3D.new()
					query.position=camp.global_position+Vector3(x,.7,z)
					query.collision_mask=1
					var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
					check(not blocked,"clear "+str(camp.name)+" "+str(query.position))
			check(g.actors[i].texture!=null and g.poses[i].size()==4,"imported sprite")
		g.tick(43200,false)
		for i in g.cloth.size():check(absf(g.cloth[i].rotation.z-g.rest_angles[i])<=.081,"cloth motion")
		g.tick(43200,true)
		for i in g.actors.size():check(g.actors[i].texture==g.poses[i][0],"reduced motion")
		for i in g.cloth.size():check(g.cloth[i].rotation.z==g.rest_angles[i],"reduced cloth")
		print("WAYSIDE_REGION ",id," meshes=",g.find_children("*","MeshInstance3D",true,false).size())
		if id!="chimecross":
			world.region_stream._discard(stream_id)
			await process_frame
			check(not is_instance_valid(g),"region freed")
	print("WAYSIDE_LIFE ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
