extends SceneTree
const Main=preload("res://main.tscn")
const Zones=preload("res://scripts/zones.gd")
const Biome=preload("res://scripts/biome.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("INNER_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate();root.add_child(w)
	await process_frame
	var plans:Dictionary=w.get_meta("inner_heritage",{})
	check(plans.size()==6,"six biome plans")
	var count:=0
	for zone in Zones.LIST:
		if not plans.has(zone.name):continue
		var plan:Dictionary=plans[zone.name]
		var points:Array=plan.points
		check(points.size()==(12 if Lite.on() else 24),"density "+zone.name)
		count+=points.size()
		for i in points.size():
			var at:Vector3=points[i]
			check(Biome.land(at)==zone.name and Zones.rect(zone).grow(-2).has_point(Vector2(at.x,at.z)),"zone bounds")
			check(not w.scenery_builder.walkway(at,1.0) and Biome.water_distance(Vector2(at.x,at.z))>=1.1,"path and water clearance")
			check(at.distance_to(Zones.waystone(zone))>=3,"waystone clearance")
			for d in Zones.DUNGEONS.values():check(at.distance_to(d.door)>=3,"door clearance")
			for j in Zones.SPOTS.size():check(at.distance_to(Zones.spawn_at(zone,j))>=3,"spawn clearance")
			for j in range(i+1,points.size()):check(at.distance_to(points[j])>=2.5,"cluster spacing")
		w.world_stream.update(Vector3(zone.at.x+30,0,zone.at.y+25),true)
		var instances:=0
		for i in range(plan.first,plan.end):
			var record:Dictionary=w.world_stream.records[i]
			instances+=record.transforms.size()
			check(w.world_stream.live.has(i) and not record.shadows,"stream residency")
			if w.world_stream.live.has(i):
				var node:MultiMeshInstance3D=w.world_stream.live[i]
				check(node.multimesh.mesh.get_surface_count()==1,"one surface")
				check(node.multimesh.mesh.surface_get_material(0) is ShaderMaterial,"vertex material")
		check(instances==points.size(),"registered instances")
		print("INNER_ZONE ",zone.name," ",points.size())
	# Move away and ensure eastern batches release.
	w.world_stream.update(Vector3.ZERO,true)
	for zone in Zones.LIST:
		var plan:Dictionary=plans.get(zone.name,{})
		if plan.is_empty():continue
		for i in range(plan.first,plan.end):check(not w.world_stream.live.has(i),"evicted east cluster")
	var relics:=0
	for id in Zones.DUNGEONS:
		var key:String="dungeon:"+id
		w.region_stream.ensure(key)
		await process_frame
		check(w.region_stream.live.has(key),"arena "+id)
		if not w.region_stream.live.has(key):continue
		var arena:Node3D=w.region_stream.live[key].root
		var found:=0
		for n in arena.get_children():
			if not n.has_meta("inner_relic"):continue
			found+=1
			check(n.get_meta("inner_relic")==id,"theme")
			var at:Vector3=n.global_position-Zones.arena(id)
			check(is_equal_approx(absf(at.x),4.9) and is_equal_approx(at.z,-7.94),"wall placement")
			check(n.find_children("*","CollisionObject3D",true,false).is_empty(),"no extra physics")
			check(n.find_children("*","Light3D",true,false).is_empty(),"no new light")
			var meshes:=n.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"single mesh")
			if meshes.size()==1:check(meshes[0].mesh.get_surface_count()==1 and meshes[0].material_override is ShaderMaterial,"single surface material")
		check(found==2,"two relics "+id)
		relics+=found
		w.region_stream._discard(key)
		await process_frame
		check(not is_instance_valid(arena),"arena eviction")
	print("INNER_PASS ",count," clusters; ",relics," relics; ",checks," checks; ",failures," failures; lite=",Lite.on())
	w.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
