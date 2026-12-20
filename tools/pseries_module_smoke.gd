extends SceneTree
const Main=preload("res://main.tscn")
const Module=preload("res://scripts/region_module.gd")
const Cloud=preload("res://scripts/cloudgrove.gd")
func _initialize()->void:
	call_deferred("_run")
func fail(msg:String)->void:
	push_error(msg)
	quit(1)
func signatures(nodes:Array)->Array[String]:
	var out:Array[String]=[]
	for n in nodes:
		if n is MeshInstance3D:
			out.append(str(n.position.snapped(Vector3.ONE*.001))+" "+str(n.mesh.get_aabb().size.snapped(Vector3.ONE*.001))+" "+n.mesh.get_class())
		elif n is StaticBody3D:
			out.append(str(n.position.snapped(Vector3.ONE*.001))+" "+str(n.get_child(0).shape.size)+" Static")
		elif n is Label3D:
			out.append(str(n.position.snapped(Vector3.ONE*.001))+" "+n.text)
	out.sort()
	return out
func _run()->void:
	var layout:=Module.read("res://content/regions/silverwind_gardens.json")
	var pilot:=Module.read("res://tools/fixtures/willowmere_pilot.json")
	if layout.is_empty() or pilot.is_empty():
		fail("Manifest invalid")
		return
	var failures:=0
	for key in ["kind","material","position","size"]:
		var invalid:=layout.duplicate(true)
		invalid.objects[0][key]="invalid"
		if Module.valid(invalid):
			fail("Accepted invalid "+key)
			return
		failures+=1
	var invalid:=layout.duplicate(true)
	invalid.optional_packs=["unknown"]
	if Module.valid(invalid):
		fail("Accepted unknown pack")
		return
	failures+=1
	invalid=layout.duplicate(true)
	invalid.objects.resize(257)
	if Module.valid(invalid):
		fail("Accepted oversized layout")
		return
	failures+=1
	var world=Main.instantiate()
	root.add_child(world)
	var white:Material=world._glow(Color.WHITE,0)
	var blue:Material=world._glow(Color.BLUE,0)
	var gold:Material=world._glow(Color.GOLD,0)
	var at:=func(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z)+Vector3(0,0,400)
	var start:int=world.get_child_count()
	Cloud._silverwind(world,at,white,blue,gold)
	var generated:Array=world.get_children().slice(start)
	if not world.has_meta("silverwind_module_loaded"):
		fail("Fallback unexpectedly used")
		return
	var authored:=signatures(generated)
	for n in generated:
		world.remove_child(n)
		n.queue_free()
	start=world.get_child_count()
	Cloud._silverwind_fallback(world,at,white,blue,gold)
	var fallback:Array=world.get_children().slice(start)
	if authored!=signatures(fallback):
		fail("Silverwind module differs from original geometry")
		return
	for n in fallback:
		world.remove_child(n)
		n.queue_free()
	var materials:Dictionary={"cobble":world.mats.cobble,"wood":world.mats.wood,"white":white,"blue":blue,"gold":gold,"seed_glow":gold}
	var pilot_at:=func(x:float,y:float,z:float)->Vector3:return Vector3(x,y,z+400)
	start=world.get_child_count()
	if not Module.build(world,pilot,pilot_at,materials,Cloud._tree,Cloud._landmark_label):
		fail("Alternate module failed")
		return
	var parts:Array=world.get_children().slice(start)
	var owner:=Node3D.new()
	world.add_child(owner)
	for n in parts:
		n.reparent(owner,true)
	await physics_frame
	await physics_frame
	var query:=PhysicsPointQueryParameters3D.new()
	query.position=Vector3(-5,.6,396)
	if not world.get_world_3d().direct_space_state.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D):
		fail("Pilot solid obstacle not present")
		return
	world.remove_child(owner)
	owner.queue_free()
	await physics_frame
	await physics_frame
	if not world.get_world_3d().direct_space_state.intersect_point(query).is_empty():
		fail("Pilot collision still resident after eviction")
		return
	var result:Dictionary={"module":layout.id,"authored_objects":layout.objects.size(),"matching_scene_children":authored.size(),"invalid_cases_rejected":failures,"pilot":pilot.id,"pilot_objects":pilot.objects.size(),"pilot_scene_children":parts.size(),"pilot_collision_eviction":true}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/qa/pseries6"))
	var f:=FileAccess.open("res://build/qa/pseries6/module.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(result,"  "))
	f.close()
	print("MODULE_PASS ",JSON.stringify(result))
	world.queue_free()
	await process_frame
	quit(0)
