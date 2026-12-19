extends SceneTree
const Main=preload("res://main.tscn")
const H=preload("res://scripts/hinterland_environment.gd")
const W=preload("res://scripts/hinterland_waystations.gd")
const D=preload("res://scripts/hinterland_data.gd")
const M=preload("res://scripts/hinterland_merchants.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("HERITAGE_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func audit(n:Node,id:String)->void:
	check(is_instance_valid(n),"model "+id)
	if n==null:return
	check(n.get_meta("hinterland_environment_id","")==id,"identity "+id)
	var meshes:=n.find_children("*","MeshInstance3D",true,false)
	check(meshes.size()==1,"mesh "+id)
	if meshes.size()==1:
		check(meshes[0].mesh.get_surface_count()==1,"surface "+id)
		check(meshes[0].material_override is ShaderMaterial,"material "+id)
	check(n.find_children("*","CollisionObject3D",true,false).is_empty(),"no physics "+id)
	check(n.find_children("*","Light3D",true,false).is_empty(),"no light "+id)
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var world=Main.instantiate();root.add_child(world)
	await process_frame
	for id in H.DISTRICTS:
		var stream:String="willowmere_fen" if id=="willowmere" else id
		if id!="chimecross":world.region_stream.ensure(stream)
		await physics_frame
		var g:=world.find_child("Hinterlands_"+id,true,false) as Node3D
		var stations:=world.find_child("HinterlandWaystations_"+id,true,false) as Node3D
		var merchant:=world.find_child("HinterlandMerchant_"+id,true,false) as Node3D
		check(g!=null and stations!=null and merchant!=null,"region "+id)
		if g==null or stations==null or merchant==null:continue
		for i in 3:
			var kind:String="district_"+H.DISTRICTS[id][i]
			if id=="willowmere":
				# Moonreed/Shellsong/Tideglass carry bespoke marsh centrepieces
				# (willowmere_marsh_art) instead of the shared heritage prop;
				# hinterland_scenery skips heritage.add for these districts.
				check(g.get_child(i).get_node_or_null("Environment_"+kind)==null,"heritage skipped "+kind)
				var piece:String=["moon_basin","shell_cairn","mirror_pool"][i]
				var found:=false
				for n in world.find_children("*","Node3D",true,false):
					if n.get_meta("marsh_asset","")==piece:found=true
				check(found,"bespoke centrepiece "+piece)
			else:
				audit(g.get_child(i).get_node_or_null("Environment_"+kind),kind)
			kind="station_"+W.CAMPS[id][i][6]
			audit(stations.get_child(i).get_node_or_null("Environment_"+kind),kind)
			check(stations.actors[i].texture!=null,"inhabited station")
		var wagon:String="wagon_"+H.WAGONS[id]
		audit(merchant.cart.get_node_or_null("Environment_"+wagon),wagon)
		merchant.set_process(false)
		merchant.tick(0.0)
		var before:Vector3=merchant.cart.global_position
		merchant.tick(45.0)
		check(merchant.cart.global_position.distance_to(before)>1.0 and merchant.stop_index==-1,"moving wagon "+id)
		check(merchant.actor.texture!=null,"merchant art "+id)
		if id!="chimecross":
			world.region_stream._discard(stream)
			await process_frame
			check(not is_instance_valid(g) and not is_instance_valid(stations) and not is_instance_valid(merchant),"stream cleanup "+id)
	print("HERITAGE_PASS 18 heritage + 3 bespoke props; ",checks," checks; ",failures," failures")
	world.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
