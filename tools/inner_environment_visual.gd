extends SceneTree
const Zones=preload("res://scripts/zones.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var world:Node3D=load("res://main.tscn").instantiate();root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=qa.path_join("visual_scratch.json")
	game.new_game("bellstaff");game.started=true;game.hud.close_menus()
	world.arrival.finish();world.arrival.set_process(false);game.hud.hide()
	var plans:Dictionary=world.get_meta("inner_heritage")
	for i in [0,2,3,4,5]:
		var zone:Dictionary=Zones.LIST[i]
		var at:Vector3=plans[zone.name].points[0]
		game.dungeon._move(at+Vector3(0,0,1.6))
		world._update_weather(.016)
		for j in 10:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("zone_"+str(i)+".png"))!=OK:quit(3);return
	for id in ["sunken","forge","deep"]:
		game.dungeon._move(Zones.arena(id)+Vector3(4.9,0,-5.4))
		world._update_weather(.016)
		for j in 10:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("arena_"+id+".png"))!=OK:quit(3);return
	print("INNER_VISUAL_PASS")
	quit(0)
