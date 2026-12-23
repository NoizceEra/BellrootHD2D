extends SceneTree
const Main=preload("res://main.tscn")
const Routes=preload("res://scripts/underroot/routes.gd")
const Registry=preload("res://scripts/region_registry.gd")
const Look=preload("res://scripts/look.gd")
const Enemy=preload("res://scripts/enemy.gd")
const Lebellia=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
const Wardrobe=preload("res://scripts/field_wardrobe.gd")
var checks:=0
var failures:=0
func check(label:String,ok:bool)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scratch:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if scratch.is_empty() or not DirAccess.dir_exists_absolute(scratch):quit(2);return
	var registry:=Registry.new()
	check("default registry no preview",registry.destination(Routes.gate(Routes.IDS[0],false))=="")
	var main:Node=Main.instantiate()
	root.add_child(main)
	await process_frame
	var g:Node=main.game
	g.save_path=scratch.path_join("underroot-wave03.json")
	g.new_game("bellstaff")
	g.started=true
	g.hud.close_menus()
	await process_frame
	if g.world.arrival.locked():g.world.arrival.finish()
	g.world.arrival.story_available=false
	g.flags.quests["m24_lantern"]={"n":1,"done":true}
	g.flags.testimonies=["lebellia_charter","lebellia_council","lebellia_records"]
	var desk:=Lebellia.npc("watch")
	g.dungeon._move(Lebellia.at(float(desk.x),float(desk.z)))
	await physics_frame
	await physics_frame
	if not Routes.enabled():
		check("default entry denied",not g.underroot_route(Routes.IDS[0]))
		check("default registration denied",not registry.enable_underroot_preview())
		check("default enemy art denied",Enemy.regional_frame("sporeling",0,0)==null)
		check("default wardrobe unchanged",Look.compose_regional("look:robe0.none.staff0",0,0,{"top":"survey-lantern-coat"}).get_data()==Look.compose("look:robe0.none.staff0",0,0).get_data())
		print("UNDERROOT_INTEGRATION_DEFAULT: %d checks, %d failures" % [checks,failures])
		main.queue_free()
		await process_frame
		quit(0 if failures==0 else 1)
		return
	check("no charter denied",not g.underroot_route(Routes.IDS[0]))
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter accepted",g.accept_underroot_charter())
	check("entry button actual desk",Lebellia.interact(g))
	var b:Button
	for n in g.hud.windows.find_children("*","Button",true,false):
		if n.text=="Enter the Underroot":b=n
	check("entry button present",is_instance_valid(b))
	if not is_instance_valid(b):quit(1);return
	b.pressed.emit()
	await physics_frame
	await physics_frame
	check("actual landing",g.world.region_stream.current==Routes.IDS[0] and Routes.at(g.player.global_position)==Routes.IDS[0])
	check("landing streamed",g.world.region_stream.live.has(Routes.IDS[0]))
	check("remote route rejected",not g.underroot_route(Routes.IDS[1]))
	check("unknown route rejected",not g.underroot_route("bogus"))
	var from:Vector3=g.player.global_position
	g.player.forced_input=Vector2.RIGHT
	for tick in 90:await physics_frame
	g.player.forced_input=Vector2.ZERO
	check("actual player walks on landing",g.player.global_position.x>from.x+3.0 and Routes.at(g.player.global_position)==Routes.IDS[0])
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=Routes.gate(Routes.IDS[0],true)
			check("render refuge travel",g.underroot_route(Routes.IDS[1]))
			g.player.global_position=Routes.CENTERS[Routes.IDS[1]]+Vector3(0,0,-1.8)
			g.world._follow(1.0)
			for tick in 10:await process_frame
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			var err:=img.save_png(arg.trim_prefix("--capture="))
			check("actual game screenshot",err==OK)
			print("UNDERROOT_MAIN_CAPTURE %s %d checks, %d failures" % [str(img.get_size()),checks,failures])
			main.queue_free()
			await process_frame
			quit(0 if failures==0 else 1)
			return
	var before:Dictionary=g.flags.duplicate(true)
	for cycle in 25:
		g.player.global_position=Routes.gate(Routes.IDS[0],true)
		check("travel refuge "+str(cycle),g.underroot_route(Routes.IDS[1]))
		await physics_frame
		check("only refuge resident",g.world.region_stream.live.has(Routes.IDS[1]) and not g.world.region_stream.live.has(Routes.IDS[0]))
		var group:Node=g.world.region_stream.live[Routes.IDS[1]].root
		check("eight dressed residents",group.find_children("RegionalGarment","Sprite3D",true,false).size()==8)
		for resident in preload("res://scripts/underroot/refuge_life.gd").PEOPLE:
			check("unique resident "+resident,group.find_children("Resident_"+resident,"Node3D",true,false).size()==1)
		check("return landing "+str(cycle),g.underroot_route(Routes.IDS[0]))
		await physics_frame
		check("only landing resident",g.world.region_stream.live.has(Routes.IDS[0]) and not g.world.region_stream.live.has(Routes.IDS[1]))
	check("no inventory mutation",g.flags.bag==before.bag and g.flags.coins==before.coins)
	check("underground checkpoint",g.save_game())
	var saved:=Store.read(g.save_path)
	check("safe saved position",saved.pos==[Lebellia.RETURN.x,Lebellia.RETURN.z])
	g.player.global_position=Routes.gate(Routes.IDS[0],false)
	check("return Lebellia",g.underroot_route("lebellia") and Lebellia.holds(g.player.global_position))
	check("reload returns mainland",g.load_game() and not Lebellia.holds(g.player.global_position) and Routes.at(g.player.global_position)=="")
	g.dungeon._move(Lebellia.at(float(desk.x),float(desk.z)))
	check("reenter after reload",g.underroot_route(Routes.IDS[0]))
	g.shared_presence.connecting=true
	check("shared connection rejects route",not g.underroot_route("lebellia"))
	check("lost gate safe fallback",g.underroot_interact() and Routes.at(g.player.global_position)=="")
	g.shared_presence.connecting=false
	var stock:=Look.compose("look:robe0.none.staff0",0,0).get_data()
	for piece in Look.REGIONAL_PREVIEW:
		var slot:String=Look.REGIONAL_PREVIEW[piece]
		for weapon in ["staff0","sword0","hammer0","bow0"]:
			for direction in [0,2,4,6]:
				var id:String="look:robe0.none."+weapon
				var regular:=Look.compose(id,direction,0)
				var variant:=Look.compose_regional(id,direction,0,{slot:piece})
				check("compositor "+piece+" "+weapon+" "+str(direction),variant.get_size()==Vector2i(80,80) and variant.get_data()!=regular.get_data())
		check("no ownership registration "+piece,not Wardrobe.OPTIONS[slot].has(piece))
	check("stock look unchanged",Look.compose("look:robe0.none.staff0",0,0).get_data()==stock)
	check("unknown clothing fallback",Look.compose_regional("look:robe0.none.staff0",0,0,{"top":"unknown"}).get_data()==stock)
	for id in Enemy.REGIONAL_ART:
		for lite in [false,true]:
			for dir in 8:
				for col in [0,5,10,14]:
					var f:=Enemy.regional_frame(id,dir,col,lite)
					var cell:float=(192.0 if id=="rootglass_warden" else 96.0)*(.5 if lite else 1.0)
					check("atlas "+id,f!=null and f.region==Rect2(col*cell,dir*cell,cell,cell))
	check("unknown art rejected",Enemy.regional_frame("unknown",0,0)==null)
	check("ordinary enemy variant unchanged",Enemy.variant_for("beetle","brasswing_scarab")=="beetle")
	print("UNDERROOT_INTEGRATION: %d checks, %d failures" % [checks,failures])
	main.process_mode=Node.PROCESS_MODE_DISABLED
	g.sfx.music_on=false
	g.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
