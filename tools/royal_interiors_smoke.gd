extends SceneTree
const Main=preload("res://main.tscn")
const Rooms=preload("res://scripts/interiors.gd")
const Lite=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("ROYAL_ROOM_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate();root.add_child(w)
	await process_frame
	var count:=0
	var props:=0
	for id in Rooms.LIST:
		if not Rooms.LIST[id].get("capital_local",false):continue
		w.game.dungeon._move(Rooms.entry_spot(id))
		await physics_frame
		await physics_frame
		var room:Node3D=w.room_stream.live.get(id)
		check(room!=null,"room "+id)
		if room==null:continue
		var kind:String=id.trim_prefix("lebellia_")
		var rug:=room.find_child("RoyalWovenRug",true,false) as MeshInstance3D
		check(rug!=null and rug.material_override.albedo_texture.resource_path.ends_with("rug_"+kind+".png"),"unique woven rug "+id)
		var heraldry:=0
		for n in room.find_children("*","Node3D",true,false):
			if n.get_meta("royal_room_crest","")==kind:heraldry+=1
		check(heraldry==2,"two themed wall crests "+id)
		var record_count:=0
		var furniture_count:=0
		for n in room.find_children("*","Node3D",true,false):
			if not n.has_meta("capital_environment_id"):continue
			var key:String=n.get_meta("capital_environment_id")
			if not key.begins_with("record_") and not key.begins_with("furniture_"):continue
			props+=1
			if key.begins_with("record_"):record_count+=1
			else:furniture_count+=1
			check(key.ends_with(kind),"room specific asset")
			var meshes:=n.find_children("*","MeshInstance3D",true,false)
			check(meshes.size()==1,"single mesh")
			if meshes.size()==1:
				check(meshes[0].mesh.get_surface_count()==1 and meshes[0].material_override is ShaderMaterial,"one colored surface")
			check(n.find_children("*","CollisionObject3D",true,false).is_empty() and n.find_children("*","Light3D",true,false).is_empty(),"no new physics or lights")
		check(record_count==1,"one record "+id)
		var expected:int=0 if kind in ["hearth","guildhall","archive"] else (4 if kind in ["court","conservatory"] else (1 if kind=="foundry" else 2))
		check(furniture_count==expected,"furniture census "+id)
		check(room.find_child("CapitalRoomHost",true,false)!=null and room.find_child("CapitalRoomRecord",true,false)!=null,"host and record preserved")
		var space=w.get_world_3d().direct_space_state
		for z in [-1.3,0.0,1.0,2.0,3.0]:
			var query:=PhysicsPointQueryParameters3D.new()
			query.position=Rooms.centre(id)+Vector3(0,.5,z);query.collision_mask=1
			check(not space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D),"aisle "+id)
		count+=1
		print("ROOM ",id," ",record_count+furniture_count)
		w.game.dungeon._move(Rooms.LIST[id].door+Vector3(0,0,.7))
		await physics_frame
		check(w.room_stream.live.size()<=2,"room cache")
	check(count==11 and props==30,"full census")
	print("ROYAL_INTERIORS ",count," rooms; ",props," props; ",checks," checks; ",failures," failures; lite=",Lite.on())
	w.queue_free();await process_frame
	quit(0 if failures==0 else 1)
