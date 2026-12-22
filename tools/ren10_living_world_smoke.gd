extends SceneTree
const Enemy:=preload("res://scripts/enemy.gd")
const Actor:=preload("res://scripts/online_visual.gd")
const Main:=preload("res://main.tscn")
const Willow:=preload("res://scripts/willowmere.gd")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Resident:=preload("res://scripts/willow_resident.gd")
const Rooms:=preload("res://scripts/interiors.gd")
const Items:=preload("res://scripts/items.gd")
const Save:=preload("res://scripts/save_store.gd")
const Sfx:=preload("res://scripts/sfx.gd")
const Lite:=preload("res://scripts/lite.gd")
var fails:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,msg:String)->void:
	if not ok:
		fails+=1
		push_error(msg)
func use(game:Node,at:Vector3)->void:
	game.player.global_position=at
	game.interact()
	game.hud.dialog_panel.visible=false
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=0 if "--ren10-full" in OS.get_cmdline_user_args() else 1
	var world:=Main.instantiate()
	root.add_child(world)
	var game:Node=world.game
	game.save_path=qa.path_join("ren10.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.title_screen.visible=false
	game.hud.select_panel.visible=false
	game.hud.pause_menu.visible=false
	game.hud.close_menu_pages()
	paused=false
	game.player.level=14
	game.player.refresh_stats()
	use(game,Willow.FERRY)
	var group:Node3D=world.region_stream.live.willowmere.root
	var vendor:Node3D=group.get_node("reedtraveller")
	check(vendor.route.size()==4 and vendor.get_child_count()>=1,"Merchant schedule and moving sign")
	await physics_frame
	await physics_frame
	var space:PhysicsDirectSpaceState3D=world.get_world_3d().direct_space_state
	var probe:=PhysicsPointQueryParameters3D.new()
	probe.collision_mask=1
	var samples:=0
	for id in ["turtle_bracken","turtle_talla","owl_archivist","reedtraveller"]:
		var npc:Node3D=group.get_node(id)
		for i in range(0,48):
			var p:=Resident.position_at(npc.route,float(i)*.5)
			probe.position=p+Vector3(0,.5,0)
			check(Willow.reedgate_holds(p) and space.intersect_point(probe,8).all(func(hit):return not hit.collider is StaticBody3D),"Schedule collision "+id+" "+str(i))
			samples+=1
	game.player.global_position=Willow.landing()
	vendor.elapsed=0.0
	vendor.tick=0.0
	vendor._process(4.5)
	check(vendor.global_position.x>-105.0,"Vendor actually walks")
	use(game,vendor.global_position)
	check(game.hud.windows.mode=="willow_shop" and Rooms.willow_counter(game),"Actual travelling shop entry")
	game.flags.coins=500
	var amount:=Items.count(game.flags,"potion_red")
	check(Fen.transaction(game,func():return Fen.buy(game.flags,"potion_red")) and Items.count(game.flags,"potion_red")==amount+1 and game.flags.coins==482,"Purchase through existing transactional contract")
	var location:Vector3=vendor.global_position
	vendor.tick=0.0
	vendor._process(6.0)
	check(vendor.global_position.distance_to(location)<.01,"Vendor waits while speaking")
	game.player.global_position=Willow.landing()
	game.hud.windows._process(.25)
	check(not game.hud.windows.visible,"Walking away closes shop")
	use(game,Willow.FESTIVAL)
	check(not game.flags.get("willow_festival",false) and not group.get_node("LanternVigil").visible,"Chapter gates festival")
	for id in Willow.SITES:
		use(game,Willow.CENTRE+Willow.SITES[id].at)
	check(Willow.complete(game.flags),"Original records still reachable")
	game.flags.willowmere_journey={"phase":3,"defeated":[],"sluices":["west","east"],"choice":"share","patrol":false,"patrols":0}
	Items.add(game.flags,"wickthread",2)
	Items.add(game.flags,"lantern_amber",1)
	var before:int=game.flags.coins
	var old:Dictionary=game.flags.duplicate(true)
	var blocker:=FileAccess.open(qa.path_join("blocker"),FileAccess.WRITE)
	check(blocker!=null,"Blocker file writable")
	if blocker!=null:
		blocker.store_string("not a directory")
		blocker.close()
	var path:String=game.save_path
	game.save_path=qa.path_join("blocker/save.json")
	use(game,Willow.FESTIVAL)
	check(game.flags==old and not group.get_node("LanternVigil").visible,"Failed save rolls back festival")
	game.save_path=path
	use(game,Willow.FESTIVAL)
	check(game.flags.get("willow_festival",false) and group.get_node("LanternVigil").visible,"Actual vigil completion and scene state")
	check(game.flags.coins==before+60 and Items.count(game.flags,"wickthread")==Items.count(old,"wickthread")-2 and Items.count(game.flags,"lantern_amber")==Items.count(old,"lantern_amber")-1,"Exact material cost and reward")
	use(game,Willow.FESTIVAL)
	check(game.flags.coins==before+60 and not Willow.offer_festival(game.flags),"Repeat reward rejected")
	check(game.save_game() and game.load_game() and game.flags.willow_festival,"Festival persists")
	use(game,Willow.FERRY)
	check(world.region_stream.live.willowmere.root.get_node("LanternVigil").visible,"Festival restored after streaming")
	var data:=Save.read(path)
	data.flags.willow_festival="yes"
	check(not Save.valid(data),"Reject invalid festival type")
	data.flags.willow_festival=true
	data.flags.erase("willowmere_journey")
	check(not Save.valid(data),"Reject completed festival without completed chapter")
	check(Sfx.theme_for("Willowmere")=="willowmere" and Sfx.theme_for("Siltbound Vault")=="depths","Audio mapping")
	var art_frames:=0
	for kind in Enemy.FEN_ART:
		var variant:String=Enemy.FEN_ART[kind]
		check(Enemy.variant_for(kind,variant)==variant,"Registered regional art")
		check(Enemy.variant_for("imp",variant)=="imp","Reject unrelated art")
		for d in 8:
			for col in 15:
				var tex:=Enemy.frame_of(variant,d,col)
				check(tex!=null and tex.get_width()==(48 if Lite.on() else 96),"Regional art frame")
				art_frames+=1
		var actor:=Actor.new()
		actor.configure(kind,kind,true,variant)
		check(actor.sheet_key.ends_with(variant+".png"),"Remote actor uses regional art")
		actor.free()
	game.dungeon._move(Fen.landing())
	for enemy in game.enemies:
		if enemy.has_meta("fen_spawn"):
			check(enemy.visual_kind==Enemy.FEN_ART.get(enemy.kind,enemy.kind),"Actual local encounter uses variant "+enemy.kind)
	print("REN10_ART_FRAMES=",art_frames)
	print("REN10_LIVING_WORLD mode=",("Lite" if Lite.on() else "Full")," schedule_samples=",samples," failures=",fails)
	world.queue_free()
	await process_frame
	quit(0 if fails==0 else 1)
