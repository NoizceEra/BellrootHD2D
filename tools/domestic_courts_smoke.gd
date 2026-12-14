extends SceneTree
const Main=preload("res://main.tscn")
const C=preload("res://scripts/town_domestic_courts.gd")
const Daily=preload("res://scripts/town_daily_life.gd")
const Commons=preload("res://scripts/town_commons.gd")
const Lite=preload("res://scripts/lite.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
const R=preload("res://scripts/interiors.gd")
var passed:=0
var failed:=0
func check(ok:bool,label:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("DOMESTIC_FAIL "+label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	for id in C.COURTS:
		var host:Node3D=world
		if id=="underroot":
			host=Routes.build("underroot_refuge",Lite.on())
			world.add_child(host)
		elif id!="chimecross":world.region_stream.ensure(id)
		await physics_frame
		await physics_frame
		var g:Node3D=host.find_child("DomesticCourt_"+id,true,false)
		check(is_instance_valid(g),"integrated "+id)
		if g==null:continue
		check(g.residents.size()==(1 if Lite.on() else 2),"resident budget")
		check(g.find_children("*","CollisionObject3D",true,false).is_empty(),"no added collider")
		check(g.find_children("*","Light3D",true,false).is_empty(),"no added light")
		check(g.find_children("*","MeshInstance3D",true,false).size()<=27,"mesh budget")
		var space=world.get_world_3d().direct_space_state
		for x in [-1.45,-.7,0,.7,1.45]:
			for z in [-1.20,-.55,0,.55,1.2]:
				for y in [.2,.7,1.2]:
					var query:=PhysicsPointQueryParameters3D.new()
					query.position=g.global_position+Vector3(x,y,z)
					query.collision_mask=1
					var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
					check(not blocked,"footprint "+id+" "+str(query.position))
				if id=="cloudgrove":check(Cloud.walkable(g.global_position.x+x,g.global_position.z+z),"sky ground")
		for row in Daily.SCENES[id]:
			check(Vector2(row[4],row[5]).distance_to(Vector2(C.COURTS[id][2],C.COURTS[id][3]))>2.8,"work clearance "+id)
		for row in Commons.PLACES[id]:
			check(Vector2(row[3],row[4]).distance_to(Vector2(C.COURTS[id][2],C.COURTS[id][3]))>3.0,"commons clearance "+id)
		for row in R.LIST.values():
			check(row.door.distance_to(g.global_position)>2.7,"door clearance "+id)
		g.viewer=null
		g.tick(0,false)
		check(is_equal_approx(g.residents[0].position.x,-.65),"initial pause")
		g.tick(4.5,false)
		check(is_equal_approx(g.residents[0].position.x,0),"moving midpoint")
		check(g.residents[0].texture!=g.idle[0],"walking frame")
		g.tick(7,false)
		check(is_equal_approx(g.residents[0].position.x,.65),"far pause")
		g.tick(10.5,false)
		check(is_equal_approx(g.residents[0].position.x,0),"return midpoint")
		for j in 49:
			g.tick(j*.25+43200,false)
			check(absf(g.residents[0].position.x)<=.651,"bounded route")
		g.tick(10.5,true)
		check(is_equal_approx(g.residents[0].position.x,-.65) and g.residents[0].texture==g.idle[0],"reduced motion")
		for j in g.cloth.size():check(g.cloth[j].rotation.z==g.cloth_base[j],"reduced fabric")
		for s in g.residents:check(s.texture!=null,"imported actor")
		print("DOMESTIC_REGION ",id," residents=",g.residents.size()," meshes=",g.find_children("*","MeshInstance3D",true,false).size())
		if id=="underroot":host.queue_free()
		elif id!="chimecross":world.region_stream._discard(id)
		await process_frame
		if id!="chimecross":check(not is_instance_valid(g),"stream cleanup")
	print("DOMESTIC_COURTS ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
