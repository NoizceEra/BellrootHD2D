extends SceneTree
const Main=preload("res://main.tscn")
const G=preload("res://scripts/hamlet_gardens.gd")
const D=preload("res://scripts/hinterland_data.gd")
const S=preload("res://scripts/hinterland_sites.gd")
const W=preload("res://scripts/hinterland_waystations.gd")
const V=preload("res://scripts/wayside_voices.gd")
const M=preload("res://scripts/hinterland_merchants.gd")
const I=preload("res://scripts/items.gd")
const Lite=preload("res://scripts/lite.gd")
var passed:=0
var failed:=0
func check(ok:bool,msg:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("HAMLET_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	var path:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if path.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.save_path=path.path_join("hamlet.json")
	if FileAccess.file_exists(game.save_path):quit(2);return
	game.choose_class("bellstaff")
	game.ensure_gear()
	check(game.save_game(),"initial save")
	var seen:Dictionary={}
	for id in G.GARDENS:
		var stream_id:String="willowmere_fen" if id=="willowmere" else id
		if id!="chimecross":world.region_stream.ensure(stream_id)
		await physics_frame
		await physics_frame
		var g:Node3D=world.find_child("HamletGardens_"+id,true,false)
		check(g!=null,"native integration "+id)
		if g==null:continue
		check(g.actors.size()==3,"resident count")
		check(g.find_children("*","CollisionObject3D",true,false).is_empty(),"no colliders")
		check(g.find_children("*","Light3D",true,false).is_empty(),"no lights")
		var space=world.get_world_3d().direct_space_state
		var rows:Array=D.HOME if id=="chimecross" else D.SKY if id=="cloudgrove" else D.FEN
		var foes:Array=D.HOME_FOES if id=="chimecross" else D.SKY_FOES if id=="cloudgrove" else D.FEN_FOES
		for i in 3:
			var row:Array=G.GARDENS[id][i]
			var p:Vector3=g.get_child(i).global_position
			var v:Vector2=row[2]
			check(rows[i][1].grow(-1.6).has_point(v),"district")
			check(D.local_only(G.spot(id,i)),"local scope")
			for r in W.CAMPS[id]:check(v.distance_to(Vector2(r[2],r[3]))>=4.3,"outpost clearance")
			for r in foes:
				var at:=Vector2(r[1].x,r[1].z) if id=="chimecross" else Vector2(r[1],r[2])
				check(v.distance_to(at)>=6,"foe clearance")
			for s in S.SITES.values():
				if s.region==id:check(s.door.distance_to(p)>=4.5 and s.habitat.distance_to(p)>=4.0,"door/habitat clearance")
			check(Geometry2D.get_closest_point_to_segment(v,M.ROUTES[id][2],M.ROUTES[id][3]).distance_to(v)>=4.5,"caravan clearance")
			for x in [-1.4,0,1.4]:
				for z in [-1.05,0,1.05]:
					for y in [.2,.7,1.2]:
						var query:=PhysicsPointQueryParameters3D.new()
						query.position=p+Vector3(x,y,z)
						query.collision_mask=1
						var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
						check(not blocked,"footprint "+id+" "+str(query.position))
			check(g.frames[i][0].atlas!=null and g.frames[i][0].atlas.get_size()==Vector2(320,80),"garment imported")
			check(not seen.has(row[3]),"distinct garment")
			seen[row[3]]=true
			game.dungeon._move(G.spot(id,i))
			check(G.nearby(game)==[id,i],"actual location")
			check(game.nearby_prompt().contains(row[0]),"actual prompt")
			var before:=I.count(game.flags,row[5])
			var prior:Dictionary=game.flags.duplicate(true)
			var save:String=game.save_path
			game.save_path=path.path_join("absent/subdir/bad.json")
			game.interact()
			check(game.flags==prior,"rollback")
			game.save_path=save
			game.shared_presence.connecting=true
			check(G.interact(game) and game.flags==prior,"shared guard")
			game.shared_presence.connecting=false
			game.interact()
			check(I.count(game.flags,row[5])==before+1 and G.key(id,i) in game.flags.chests,"gift")
			game.interact()
			check(I.count(game.flags,row[5])==before+1,"repeat blocked")
		g.tick(10,false)
		for plant in g.plants:check(absf(plant.rotation.z)<=.071,"bounded foliage")
		g.tick(10,true)
		for plant in g.plants:check(plant.rotation.z==0,"reduced foliage")
		for i in 3:check(g.actors[i].texture==g.frames[i][0],"reduced actor")
		print("HAMLET_REGION ",id," meshes=",g.find_children("*","MeshInstance3D",true,false).size())
		if id!="chimecross":
			world.region_stream._discard(stream_id)
			await process_frame
			check(not is_instance_valid(g),"stream cleanup")
	check(seen.size()==9,"all outfits")
	check(game.save_game(),"final save")
	var earned:Dictionary=game.flags.duplicate(true)
	check(game.load_game(),"reload")
	check(game.flags.bag==earned.bag,"persisted inventory")
	for id in G.GARDENS:
		for i in 3:check(G.key(id,i) in game.flags.chests,"persisted gifts")
	game.player.global_position=Vector3.ZERO
	check(G.nearby(game).is_empty() and not G.interact(game),"remote guard")
	print("HAMLET_GARDENS ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
