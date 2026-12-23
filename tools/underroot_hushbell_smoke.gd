extends SceneTree
const Main=preload("res://main.tscn")
const Routes=preload("res://scripts/underroot/routes.gd")
const Hollow=preload("res://scripts/underroot/hushbell.gd")
const Lebellia=preload("res://scripts/lebellia.gd")
const Store=preload("res://scripts/save_store.gd")
const Weather=preload("res://scripts/weather.gd")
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
	var id:="underroot_hushbell"
	if not Routes.enabled():
		check("default registry hidden",g.world.region_stream.registry.destination(Routes.gate(id,false))!=id)
		check("default entry denied",not g.underroot_route(id))
		print("HUSHBELL_DEFAULT: %d checks, %d failures" % [checks,failures])
		await silence(main)
		main.queue_free()
		await process_frame
		quit(0 if failures==0 else 1)
		return
	g.flags.chests.append("underroot_test_road_open") # story order: story_chain_smoke
	check("charter",g.accept_underroot_charter())
	check("landing",g.underroot_route(Routes.IDS[0]))
	await physics_frame
	g.player.global_position=Routes.gate(Routes.IDS[0],true)
	check("skip refuge rejected",not g.underroot_route(id))
	check("refuge",g.underroot_route(Routes.IDS[1]))
	await physics_frame
	g.player.global_position=Routes.gate(Routes.IDS[1],true)
	check("hollow",g.underroot_route(id))
	await physics_frame
	await physics_frame
	check("new map resident",g.world.region_stream.current==id and g.world.region_stream.live.has(id))
	check("return route",Routes.next_at(g.player.global_position)==Routes.IDS[1])
	check("fixed fog",Weather.at(g.player.global_position,false)=="fog" and Weather.at(g.player.global_position,true)=="fog")
	var group:Node=g.world.region_stream.live[id].root
	check("three spectral residents",group.find_children("HushbellResident_*","Sprite3D",true,false).size()==3)
	var meshes:=group.find_children("*","MeshInstance3D",true,false).size()
	var lights:=group.find_children("*","OmniLight3D",true,false).size()
	check("mesh budget",meshes<400)
	check("light budget",lights<=7)
	print("HUSHBELL_BUDGET meshes=",meshes," lights=",lights)
	var before:Dictionary=g.flags.duplicate(true)
	var start:Vector3=g.player.global_position
	g.player.forced_input=Vector2.RIGHT
	for i in 90:await physics_frame
	g.player.forced_input=Vector2.ZERO
	check("actual player walks",g.player.global_position.x>start.x+3.0 and Routes.at(g.player.global_position)==id)
	for resident in Hollow.KEEPERS:
		g.player.global_position=Routes.CENTERS[id]+Hollow.KEEPERS[resident].at
		check("resident proximity "+resident,Hollow.resident(g.player.global_position-Routes.CENTERS[id])==resident)
		check("resident interaction "+resident,g.underroot_interact())
		g.hud.close_menus()
	check("no economy change",g.flags.coins==before.coins and g.flags.bag==before.bag)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			g.player.global_position=Routes.CENTERS[id]+Vector3(0,0,0)
			g.world._follow(1.0)
			for i in 15:await process_frame
			await RenderingServer.frame_post_draw
			var im:=root.get_texture().get_image()
			check("capture",im.save_png(arg.trim_prefix("--capture="))==OK)
			print("HUSHBELL_MAIN_CAPTURE %s %d checks, %d failures" % [str(im.get_size()),checks,failures])
			await silence(main)
			main.queue_free()
			await process_frame
			quit(0 if failures==0 else 1)
			return
	for i in 20:
		g.player.global_position=Routes.gate(id,false)
		check("back to refuge",g.underroot_route(Routes.IDS[1]))
		await physics_frame
		check("east arrival",g.player.global_position.distance_to(Routes.gate(Routes.IDS[1],true))<1.0)
		check("hollow unloaded",not g.world.region_stream.live.has(id))
		check("reenter hollow",g.underroot_route(id))
		await physics_frame
		check("refuge unloaded",not g.world.region_stream.live.has(Routes.IDS[1]))
	check("save from hollow",g.save_game())
	var saved:=Store.read(g.save_path)
	check("safe mainland checkpoint",saved.pos==[Lebellia.RETURN.x,Lebellia.RETURN.z])
	g.shared_presence.connecting=true
	check("shared denied",not g.underroot_route(Routes.IDS[1]))
	check("shared safe fallback",g.underroot_interact() and Routes.at(g.player.global_position)=="")
	g.shared_presence.connecting=false
	check("reload safe",g.load_game() and Routes.at(g.player.global_position)=="")
	print("HUSHBELL_INTEGRATION: %d checks, %d failures" % [checks,failures])
	await silence(main)
	main.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)

func silence(main:Node)->void:
	main.process_mode=Node.PROCESS_MODE_DISABLED
	main.game.sfx.music_on=false
	main.game.sfx.set_process(false)
	for child in main.find_children("*","AudioStreamPlayer",true,false):
		child.stop()
		child.stream=null
	await create_timer(.5).timeout
