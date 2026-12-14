extends SceneTree
const Main=preload("res://main.tscn")
const H=preload("res://scripts/hospitality_detail.gd")
const Rooms=preload("res://scripts/interiors.gd")
const Routes=preload("res://scripts/underroot/routes.gd")
const Lite=preload("res://scripts/lite.gd")
const Sound=preload("res://scripts/civic_soundscape.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("HOSPITALITY_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w=Main.instantiate();root.add_child(w);await process_frame
	var voice=w.game.sfx.get_node("CivicSoundscape")
	voice.set_process(false)
	var total:=0
	for id in H.COMMONS:
		var host:Node3D=w
		if id=="underroot":
			host=Routes.build("underroot_refuge",Lite.on());w.add_child(host)
		elif id!="chimecross":
			w.region_stream.ensure(id);host=w.region_stream.live[id].root
		await physics_frame
		var group=host.find_child("TownCommons_"+id,true,false)
		check(group!=null,"commons "+id)
		if group==null:continue
		group.set_process(false);group.viewer=null;group.tick(1.0,false)
		for scene in group.get_children():
			var props:Array=scene.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("hospitality_model"))
			check(props.size()==1,"display "+str(scene.name))
			if props.size()!=1:continue
			var n:Node3D=props[0]
			check(n.get_meta("hospitality_model")==H.COMMONS[id][str(scene.name).trim_prefix("Gather_")],"regional art")
			check(n.find_children("*","MeshInstance3D",true,false).size()==1 and n.find_children("*","CollisionObject3D",true,false).is_empty(),"one mesh, no collider")
			total+=1
			var decor:Array=scene.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("hospitality_architecture"))
			var gardens:=0
			var canopies:=0
			for d in decor:
				var name_id:String=d.get_meta("hospitality_architecture")
				if name_id.begins_with("garden_"):gardens+=1
				elif name_id.begins_with("canopy_"):canopies+=1
				check(name_id.ends_with(H.GARDEN_THEME[id]),"regional commons decor")
				check(d.find_children("*","MeshInstance3D",true,false).size()==1 and d.find_children("*","CollisionObject3D",true,false).is_empty(),"decorative one-surface prop")
			check(gardens==(1 if Lite.on() else 2),"garden budget")
			var place_id:=str(scene.name).trim_prefix("Gather_")
			check(canopies==(1 if place_id in ["produce","porch","bazaar","ribbons"] else 0),"open canopy census")

			if scene.get_meta("civic_sound_style","")=="dining":
				check(Sound.choose(scene.global_position,[scene])==scene,"dining active")
				voice.silence();voice.cooldown=0
				voice.update_voice(scene.global_position,.25,true,.7,[scene])
				check(voice.stream!=null and voice.stream.resource_path.ends_with("dining.wav") and voice.cooldown==7.0,"crockery cue")
				group.tick(1.0,true);check(Sound.choose(scene.global_position,[scene])==null,"reduced motion silent")
				voice.silence()
		if id=="underroot":host.queue_free()
		elif id!="chimecross":w.region_stream._discard(id)
		await process_frame
	check(total==10,"all commons")
	for id in H.ROOMS:
		w.game.dungeon._move(Rooms.entry_spot(id));await physics_frame;await physics_frame
		var room:Node3D=w.room_stream.live.get(id)
		check(room!=null,"room "+id)
		if room==null:continue
		var props:Array=room.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("hospitality_model"))
		check(props.size()==1,"table "+id)
		if props.size()==1:
			check(props[0].get_meta("hospitality_model")=="inn_"+H.ROOMS[id],"regional dining")
			check(props[0].global_position.distance_to(Rooms.centre(id)+Vector3(2.6,0,1.2))<.01,"unchanged footprint")
			check(props[0].find_children("*","MeshInstance3D",true,false).size()==1,"one table mesh")
		var beds:=0
		var windows:=0
		for n in room.find_children("*","Node3D",true,false):
			if not n.has_meta("lodging_model"):continue
			var asset:String=n.get_meta("lodging_model")
			if asset.begins_with("bed_"):
				beds+=1
				check(asset=="bed_"+H.ROOMS[id],"regional bed")
			else:windows+=1
			check(n.find_children("*","MeshInstance3D",true,false).size()==1,"single mesh lodging")
		check(beds==(3 if Rooms.LIST[id].kind=="inn" else 1) and windows==3,"bed and window census")
		if id!="lebellia_hearth":
			var rug:=room.find_child("LodgeWovenRug",true,false) as MeshInstance3D
			check(rug!=null and rug.material_override.albedo_texture.resource_path.ends_with("rug_"+H.ROOMS[id]+".png"),"regional rug")
		var architecture:Array=room.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("hospitality_architecture"))
		var shelves:=0
		var panels:=0
		var hearths:=0
		for d in architecture:
			var asset:String=d.get_meta("hospitality_architecture")
			if asset.begins_with("shelf_"):shelves+=1
			elif asset.begins_with("panel_"):panels+=1
			elif asset=="hearth_royal":hearths+=1
			check(asset.ends_with(H.ROOMS[id]),"regional wall detail")
			check(d.find_children("*","MeshInstance3D",true,false).size()==1 and d.find_children("*","CollisionObject3D",true,false).is_empty(),"one mesh no collider")
		check(shelves==2 and panels==2 and hearths==(1 if id=="lebellia_hearth" else 0),"wall and hearth census")
		var query:=PhysicsPointQueryParameters3D.new()
		query.collision_mask=1
		query.position=Rooms.centre(id)+Vector3(2.6,.5,1.2)
		check(w.get_world_3d().direct_space_state.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D),"original table collider")
		query.position=Rooms.entry_spot(id)+Vector3(0,.5,0)
		check(w.get_world_3d().direct_space_state.intersect_point(query).is_empty(),"entry clear")
		check(w.room_stream.live.size()<=2,"bounded room cache")
	voice.silence();voice.cache.clear()
	w.queue_free();await process_frame
	print("HOSPITALITY ",checks," checks; ",failures," failures; lite=",Lite.on())
	quit(0 if failures==0 else 1)
