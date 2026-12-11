extends SceneTree
const City:=preload("res://scripts/lebellia.gd")
const Rooms:=preload("res://scripts/interiors.gd")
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
	world.arrival.finish()
	world.arrival.set_process(false)
	world.camera.make_current()
	game.hud.visible=false
	for id in ["lebellia_hearth","lebellia_guildhall","lebellia_archive"]:
		game.dungeon._move(Rooms.entry_spot(id)-Vector3(0,0,1.0))
		world._update_weather(.016)
		for i in 16:await process_frame
		await RenderingServer.frame_post_draw
		var shot:=root.get_texture().get_image()
		if shot.is_empty() or shot.save_png(qa.path_join(id+".png"))!=OK:quit(1);return
		print("CAPITAL_ROOM_CAPTURE ",id," ",shot.get_size())
	game.dungeon._move(City.Festival.STOPS[0]+Vector3(1,0,1))
	world._update_weather(.016)
	for i in 16:await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	if img.is_empty() or img.save_png(qa.path_join("festival_station.png"))!=OK:quit(1);return
	print("CAPITAL_CIVIC_VISUAL_PASS")
	quit(0)
