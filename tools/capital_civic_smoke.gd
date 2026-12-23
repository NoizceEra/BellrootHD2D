extends SceneTree
const Main:=preload("res://main.tscn")
const City:=preload("res://scripts/lebellia.gd")
const Festival:=preload("res://scripts/capital_festival.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Save:=preload("res://scripts/save_store.gd")
const Lite:=preload("res://scripts/lite.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1
	print("PASS " if ok else "FAIL ",label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or not DirAccess.dir_exists_absolute(qa):quit(2);return
	Lite.cached=1
	var world:=Main.instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=qa.path_join("civic.json")
	game.new_game("hammer")
	game.flags.chests.append("lebellia_test_road_open") # Chapter II gates: story_chain_smoke
	game.started=true
	game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	check(Festival.week(345600)==0 and Festival.active(345600)==0 and Festival.active(950400)==1,"Monday UTC festival parity")
	check(Rooms.at(Rooms.entry_spot("lebellia_archive"))=="lebellia_archive","Capital interior lookup retains actual room")
	check(Rooms.at(Vector3(Rooms.centre("lebellia_archive").x,0,Rooms.ROOM_Z+20))=="","Unbounded southern strip does not impersonate interior")
	check(Rooms.at(Rooms.centre("lebellia_archive")+Vector3(Rooms.W/2.0+1.0,0,0))=="","Interior lookup respects width")
	var monday:float=345600.0+604800.0*200
	var flags:Dictionary={}
	for n in 4:
		var t:=monday+604800*n
		check(not Festival.advance(flags,1,t),"Wrong-order station rejected")
		for step in 3:check(Festival.advance(flags,step,t),"Season %d station %d"%[n,step])
		check(not Festival.advance(flags,2,t),"Completed festival cannot repeat same week")
	check(Festival.completed(flags)==4 and Festival.valid(flags.capital_festivals),"All four commemorations retained in bounded album")
	check(not Festival.advance(flags,0,monday),"Clock rollback rejected")
	check(Festival.advance(flags,0,monday+604800*4) and Festival.completed(flags)==4,"New week preserves lifetime commemoration")
	check(not Festival.valid({"Seedwake":{"week":201,"steps":1,"completed":false}}),"Mismatched season/week rejected")
	check(not Festival.valid({"Seedwake":{"week":200,"steps":3,"completed":false}}),"Malformed completion rejected")
	check(not Festival.valid({"Seedwake":{"week":200,"steps":3,"completed":true,"reward":100}}),"Unknown reward data rejected")
	game.player.global_position=City.GATE
	check(City.interact(game),"Enter capital")
	# Every arrival plays a skippable film that holds prompts and interaction.
	for frame in 5:
		if world.arrival.mode=="capital":break
		await process_frame
	check(world.arrival.mode=="capital" and game.input_locked() and game.nearby_prompt()=="","Arrival film holds interaction")
	world.arrival.skip.pressed.emit()
	check(not game.input_locked(),"Skip releases interaction")
	var city:Node=world.region_stream.live.lebellia.root
	for i in 16:
		var resident:Node=city.get_node_or_null("lebellia_ecosystem_%02d"%i)
		check(is_instance_valid(resident) and not resident.occupation.is_empty() and resident.occupation_profile.x>0.0,"Occupational civic resident %d"%i)
	for i in 3:check(city.get_node_or_null("CapitalFestivalStation%d"%i)!=null,"Physical festival marker %d"%i)
	var before_coins:int=game.flags.coins
	var before_xp:int=game.player.xp
	var before_bag:Dictionary=game.flags.bag.duplicate(true)
	game.player.global_position=Festival.STOPS[1]
	check(Festival.interact(game,monday) and Festival.progress(game.flags,monday)==0,"Out-of-order in-world action unchanged")
	game.hud.dialog_panel.visible=false
	game.player.global_position=Festival.STOPS[0]
	check(City.prompt(game).contains("Seasonal activity"),"Gameplay interaction prompt")
	var good_path:String=game.save_path
	game.save_path=qa.path_join("missing-parent-for-test/civic.json")
	check(Festival.interact(game,monday) and Festival.progress(game.flags,monday)==0,"Failed save rolls back festival step")
	game.save_path=good_path
	for i in 3:
		game.player.global_position=Festival.STOPS[i]
		check(Festival.interact(game,monday) and Festival.progress(game.flags,monday)==i+1,"Real interaction records station %d"%i)
	check(game.flags.coins==before_coins and game.player.xp==before_xp and game.flags.bag==before_bag,"Festival changes no economy or XP")
	check(Festival.completed(Save.read(game.save_path).flags)==1,"Commemoration persisted")
	var corrupted:Dictionary=Save.read(game.save_path)
	corrupted.flags.capital_festivals.Seedwake.steps=4
	check(not Save.valid(corrupted),"Save rejects invalid festival data")
	var shared:Node=game.shared_presence
	if is_instance_valid(shared):
		shared.connected=true
		game.player.global_position=Festival.STOPS[0]
		check(not Festival.local_allowed(game),"Shared session cannot mutate local festival")
		shared.connected=false
	for id in ["lebellia_hearth","lebellia_guildhall","lebellia_archive"]:
		var door:Vector3=Rooms.LIST[id].door
		game.player.global_position=door
		check(Rooms.prompt(game).contains(Rooms.LIST[id].name),"Marked room door "+id)
		check(Rooms.interact(game) and Rooms.at(game.player.global_position)==id,"Enter room "+id)
		check(world.room_stream.live.has(id) and world.room_stream.live[id].get_node_or_null("CapitalRoomHost")!=null,"Furnished room with resident "+id)
		check(game.zone_at(game.player.global_position)==Rooms.LIST[id].name,"Named interior region "+id)
		check(Save.read(game.save_path).pos==[City.RETURN.x,City.RETURN.z],"Legacy-safe indoor checkpoint "+id)
		game.player.global_position=Rooms.capital_host_spot(id)
		var host_flags:Dictionary=game.flags.duplicate(true)
		check(Rooms.prompt(game).contains("Talk to the resident"),"Resident conversation prompt "+id)
		check(Rooms.interact(game) and game.flags==host_flags,"Resident conversation changes no saved progress "+id)
		game.hud.dialog_panel.visible=false
		game.player.global_position=Rooms.inspect_spot(id)
		check(Rooms.prompt(game).contains("records"),"Interior readable record "+id)
		game.player.global_position=Rooms.entry_spot(id)
		check(Rooms.interact(game) and game.player.global_position.distance_to(door+Vector3(0,0,.7))<.01,"Return to correct door "+id)
		check(world.region_stream.live.has("lebellia") and world.room_stream.live.size()<=2,"Capital reload and room residency budget")
	var directory:Node3D=world.region_stream.live.lebellia.root.find_child("CapitalBuildingDirectory",true,false)
	check(directory!=null and directory.get_child_count()==39,"Named facade for every existing building")
	var new_ids=["lebellia_court", "lebellia_exchangehall", "lebellia_foundry", "lebellia_conservatory", "lebellia_embassyhall", "lebellia_freighthall", "lebellia_observatory", "lebellia_posthouse"]
	for id in new_ids:
		var door:Vector3=Rooms.LIST[id].door
		game.dungeon._move(door)
		await physics_frame
		await physics_frame
		var space=world.get_world_3d().direct_space_state
		var query:=PhysicsPointQueryParameters3D.new()
		query.position=door+Vector3.UP*.7;query.collision_mask=1
		check(not space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D),"Walkable civic doorway "+id)
		game.hud.dialog_panel.visible=false
		check(game.nearby_prompt().contains(Rooms.LIST[id].name),"Real game prompt "+id)
		game.interact()
		check(Rooms.at(game.player.global_position)==id,"Real game entrance "+id)
		if not world.room_stream.live.has(id):continue
		var room:Node3D=world.room_stream.live[id]
		var host:Sprite3D=room.find_child("CapitalRoomHost",true,false)
		check(host!=null and host.texture!=null and host.texture.get_size()==Vector2(80,80),"Custom resident "+id)
		check(room.find_child("CapitalRoomRecord",true,false)!=null,"Authored readable record "+id)
		check(game.zone_at(game.player.global_position)==Rooms.LIST[id].name,"Named room "+id)
		await physics_frame
		await physics_frame
		space=world.get_world_3d().direct_space_state
		for z in [-1.3,0.0,1.0,2.0,3.0]:
			query.position=Rooms.centre(id)+Vector3(0,.5,z)
			check(not space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D),"Interior aisle clear "+id)
		var solid:Dictionary={"lebellia_court":Vector3(-3.6,.4,-2.8),"lebellia_exchangehall":Vector3(-3.7,.4,-1.9),"lebellia_foundry":Vector3(-3.7,.4,-2.8),"lebellia_conservatory":Vector3(-4.6,.4,-2.8),"lebellia_embassyhall":Vector3(-3.7,.4,-1.9),"lebellia_freighthall":Vector3(-3.7,.4,-1.9),"lebellia_observatory":Vector3(-3.7,.4,-1.9),"lebellia_posthouse":Vector3(-3.7,.4,-1.9)}
		query.position=Rooms.centre(id)+solid[id]
		check(space.intersect_point(query).any(func(hit):return hit.collider is StaticBody3D),"Solid civic furniture "+id)
		check(game.save_game() and Save.read(game.save_path).pos==[City.RETURN.x,City.RETURN.z],"Legacy-safe civic interior save "+id)
		var before:Dictionary=game.flags.duplicate(true)
		game.dungeon._move(Rooms.capital_host_spot(id))
		check(Rooms.action(game)==["capital_host",id],"Host action "+id)
		check(Rooms.interact(game) and before==game.flags,"Conversation does not grant progress "+id)
		game.hud.dialog_panel.visible=false
		game.dungeon._move(Rooms.inspect_spot(id))
		check(Rooms.action(game)==["inspect",id],"Inspect action "+id)
		check(Rooms.interact(game) and before==game.flags,"Read record does not grant progress "+id)
		game.hud.dialog_panel.visible=false
		game.dungeon._move(Rooms.entry_spot(id))
		check(Rooms.interact(game) and game.player.global_position.distance_to(door+Vector3(0,0,.7))<.01,"Correct return "+id)
		check(world.room_stream.live.size()<=2,"Room residency bounded "+id)
		if is_instance_valid(shared):
			game.dungeon._move(door)
			shared.connected=true
			check(Rooms.interact(game) and Rooms.at(game.player.global_position)=="","Shared entry denied "+id)
			shared.connected=false
			game.hud.dialog_panel.visible=false
	check(world.room_stream.live.size()<=2,"Room cache bounded")
	var Album:=preload("res://scripts/local_gear_album.gd")
	var Items:=preload("res://scripts/items.gd")
	var legacy:Dictionary=Save.read(game.save_path)
	legacy.flags.erase("gear_seen")
	check(Save.valid(legacy),"Legacy save without equipment album remains valid")
	check(not Album.valid(["mist"]) and not Album.valid(["w_staff1","w_staff1"]) and not Album.valid(["made_up_gear"]),"Equipment album rejects invalid designs")
	Items.add(game.flags,"w_staff1",1)
	game.flags.bank["bell_1"]=1
	check(game.save_game(),"Record bag and bank gear at checkpoint")
	check("w_staff1" in game.flags.gear_seen and "bell_1" in game.flags.gear_seen,"Bag and bank equipment recorded")
	Items.add(game.flags,"w_staff1",-1)
	game.flags.bank.erase("bell_1")
	check(game.save_game(),"Save after disposal")
	check("w_staff1" in Save.read(game.save_path).flags.gear_seen and not "w_staff1" in Album.owned(game.flags),"Sold gear stays recorded without ownership")
	var recorded:Array=game.flags.gear_seen.duplicate()
	Items.add(game.flags,"w_bow2",1)
	game.save_path=qa.path_join("missing-parent-for-test/album.json")
	check(not game.save_game() and game.flags.gear_seen==recorded,"Failed checkpoint does not commit new album records")
	game.save_path=good_path
	Items.add(game.flags,"w_bow2",-1)
	game.hud.windows.open("journal","",5)
	var filter_box:LineEdit=null
	for child in game.hud.windows.body.find_children("*","LineEdit",true,false):
		if child.placeholder_text=="Filter local equipment album":filter_box=child
	check(filter_box!=null,"Local album has filter")
	if filter_box!=null:
		filter_box.text="Silverpeal Staff"
		filter_box.text_changed.emit("Silverpeal Staff")
		var seen:=false
		for child in game.hud.windows.body.find_children("*","Label",true,false):
			if child.text=="Silverpeal Staff | Recorded":seen=true
		check(seen,"Filtered album distinguishes sold gear from held gear")
	game.hud.windows.close()
	print("CAPITAL_CIVIC_SMOKE ",checks," checks, ",failures," failures")
	world.queue_free()
	await process_frame
	quit(1 if failures else 0)
