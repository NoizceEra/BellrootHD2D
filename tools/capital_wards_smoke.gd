extends SceneTree
const Main=preload("res://main.tscn")
const L=preload("res://scripts/lebellia.gd")
const W=preload("res://scripts/lebellia_ward_life.gd")
const C=preload("res://scripts/lebellia_civic_life.gd")
const A=preload("res://scripts/settlement_activity_data.gd")
const E=preload("res://scripts/settlement_ecosystem.gd")
const R=preload("res://scripts/interiors.gd")
const F=preload("res://scripts/capital_festival.gd")
const Lite=preload("res://scripts/lite.gd")
const Depth=preload("res://scripts/ch3_lebellia_depth.gd")
var passed:=0
var failed:=0
func check(ok:bool,msg:String)->void:
	if ok:passed+=1
	else:failed+=1;push_error("CAPITAL_WARD_FAIL "+msg)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":
		quit(2);return
	var world=Main.instantiate()
	root.add_child(world)
	var game=world.game
	game.choose_class("bellstaff")
	game.ensure_gear()
	world.region_stream.ensure("lebellia")
	await physics_frame
	await physics_frame
	var region:Node3D=world.region_stream.live.lebellia.root
	var g:Node3D=region.find_child("CapitalWardLife",true,false)
	check(g!=null,"integrated capital")
	if g==null:quit(1);return
	g.set_process(false)
	check(g.get_child_count()==12 and g.actors.size()==12,"all wards inhabited")
	check(g.find_children("*","CollisionObject3D",true,false).is_empty(),"no new collision")
	check(g.find_children("*","Light3D",true,false).is_empty(),"no new lights")
	var space=world.get_world_3d().direct_space_state
	var seen:Dictionary={}
	var costumes:Dictionary={}
	var layout:=L.layout()
	var routes:Array=[]
	for r in C.ROUTES:routes.append([Vector2(r[6],r[7]),Vector2(r[8],r[9])])
	for r in A.ROUTES.lebellia:routes.append([Vector2(r[3],r[4]),Vector2(r[5],r[6])])
	for r in E.profiles.lebellia.routes:routes.append([Vector2(r[1],r[2]),Vector2(r[3],r[4])])
	for r in [[-53,7,-53,12],[-25,30,-25,35],[9,-55,14,-55],[7,54,12,54]]:routes.append([Vector2(r[0],r[1]),Vector2(r[2],r[3])])
	for i in W.WARDS.size():
		var row:Array=W.WARDS[i]
		var p:Vector3=g.get_child(i).global_position
		var v:Vector2=row[2]
		check(not seen.has(row[0]),"one scene per ward")
		seen[row[0]]=true
		check(not costumes.has(row[4]),"unique garment")
		costumes[row[4]]=true
		check(g.frames[i][0].atlas!=null and g.frames[i][0].atlas.get_size()==Vector2(800,640) and g.frames[i][0].region.size==Vector2(80,80),"imported wardrobe "+row[0])
		check(L.holds(p) and C._point_clear(v,layout),"capital bounds "+row[0])
		check(absf(v.x)>=6 and absf(v.y)>=6 and absf(absf(v.x)-19)>=4.1 and absf(absf(v.y)-18)>=4.1,"main roads clear")
		for r in routes:check(Geometry2D.get_closest_point_to_segment(v,r[0],r[1]).distance_to(v)>=2.6,"circuit clearance "+row[0])
		for r in R.LIST.values():check(r.door.distance_to(p)>=4.0,"door clearance "+row[0])
		for s in F.STOPS:check(s.distance_to(p)>=4.0,"festival clearance")
		for dx in [-1.35,0,1.35]:
			for dz in [-1.05,0,1.05]:
				for y in [.2,.7,1.2]:
					var query:=PhysicsPointQueryParameters3D.new()
					query.position=p+Vector3(dx,y,dz)
					query.collision_mask=1
					var blocked:bool=space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D)
					check(not blocked,"footprint "+row[0]+" "+str(query.position))
		game.player.global_position=W.spot(i)
		check(W.nearby(game)==i,"resident range "+row[0])
		check(game.nearby_prompt().contains(row[3]),"game prompt "+row[0])
		var old:Dictionary=game.flags.duplicate(true)
		game.interact()
		# Ch III depth (#329): first talk records exactly this ward's oral
		# history in flags.testimonies; economy/chests must not move.
		# .get() form: converse() itself guards has("testimonies"), so the
		# smoke must not dot-access a possibly-absent key.
		var voice:String=Depth.voice_for(row[0])
		var now_t:Array=game.flags.get("testimonies",[])
		var old_t:Array=old.get("testimonies",[])
		check(voice!="" and now_t.size()==old_t.size()+1 and now_t.has(voice) and not old_t.has(voice),"first talk records ward testimony "+row[0])
		check(game.flags.get("coins")==old.get("coins") and game.flags.get("chests")==old.get("chests"),"no economic mutation "+row[0])
		game.hud.dialog_panel.visible=false
		game.player.global_position=W.notice_spot(i)
		check(W.nearby(game)==-1 and W.notice_nearby(game)==i,"Distinct notice range "+row[0])
		check(game.nearby_prompt().contains(W.NOTICES[i][0]),"Ward notice prompt "+row[0])
		var notice_flags:Dictionary=game.flags.duplicate(true)
		game.interact()
		check(game.flags==notice_flags,"Notice read-only "+row[0])
		game.hud.dialog_panel.visible=false
		check(g.get_child(i).find_children("*","MeshInstance3D",true,false).size()<=30+(0 if Lite.on() else 1),"Prop budget: pennants, notice and one model")
		check(g.actors[i].modulate.a==1.0 and g.actors[i].texture is AtlasTexture and g.actors[i].texture.atlas.resource_path.begins_with("res://art/capital_pixel/"),"Blender pixel atlas in both profiles")
	for d in layout.districts:check(seen.has(d.id),"covered "+str(d.id))
	g.viewer=null
	g.tick(10,false)
	for f in g.flags:check(absf(f.rotation.z)<=.066,"banner motion")
	g.tick(10,true)
	for i in g.actors.size():check(g.actors[i].texture==g.frames[i][0] and g.flags[i].rotation.z==0,"reduced motion")
	for n in layout.npcs:
		game.player.global_position=L.at(n.x,n.z)
		check(W.nearby(game)==-1 and L.prompt(game).contains(n.name),"service preserved "+str(n.id))
	print("CAPITAL_WARD_PROPS ",g.find_children("*","MeshInstance3D",true,false).size())
	game.player.global_position=Vector3.ZERO
	world.region_stream._discard("lebellia")
	await process_frame
	check(not is_instance_valid(g),"capital stream cleanup")
	check(W.nearby(game)==-1,"no stale interaction")
	print("CAPITAL_WARDS ",passed," passed; ",failed," failures; lite=",Lite.on())
	world.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
