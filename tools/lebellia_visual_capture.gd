extends SceneTree
const City:=preload("res://scripts/lebellia.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or not DirAccess.dir_exists_absolute(qa):quit(2);return
	if DisplayServer.get_name()=="headless":quit(3);return
	var world:Node3D=load("res://main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	var game:Node=world.game
	game.save_path=qa.path_join("visual_scratch.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.close_menus()
	game.flags["chimecross_intro_seen"]=true
	game.flags["cloudgrove_intro_seen"]=true
	game.world.arrival.finish()
	game.world.arrival.set_process(false)
	world.camera.make_current()
	game.hud.visible=false
	var spots:Dictionary={"chimecross":Vector3(0,0,3),"willowmere":City.Willow.landing(),"cloudgrove":City.Cloud.landing(),"arrival":City.ARRIVAL,"plaza":City.at(1.8,12),"market":City.at(-37,3),"crown":City.at(0,-34),"commons":City.at(0,55),"embassy":City.at(-65,0)}
	for id in spots:
		game.dungeon._move(spots[id])
		world._update_weather(.016)
		for i in 12:await process_frame
		await RenderingServer.frame_post_draw
		var shot:=root.get_texture().get_image()
		if shot.is_empty() or shot.save_png(qa.path_join("city_"+id+".png"))!=OK:quit(1);return
		print("CITY_VISUAL_CAPTURE ",id," ",shot.get_size())
	# Overview uses a distinct QA-only camera, not a change to normal gameplay.
	world.set_process(false)
	var camera:=Camera3D.new()
	world.add_child(camera)
	camera.position=City.CENTER+Vector3(0,125,108)
	camera.look_at(City.CENTER)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=162
	camera.current=true
	game.hud.visible=false
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image.is_empty() or image.save_png(qa.path_join("city_overview.png"))!=OK:quit(1);return
	print("LEBELLIA_VISUAL_PASS ",image.get_size())
	quit(0)
