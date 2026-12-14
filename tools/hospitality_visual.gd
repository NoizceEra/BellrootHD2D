extends SceneTree
const Rooms=preload("res://scripts/interiors.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w:Node3D=load("res://main.tscn").instantiate();root.add_child(w)
	await process_frame
	var g:Node=w.game
	g.save_path=qa.path_join("visual_scratch.json")
	g.new_game("bellstaff");g.started=true;g.hud.close_menus()
	w.arrival.finish();w.arrival.set_process(false);g.hud.hide()
	for id in ["inn","lebellia_hearth","perch","willow_reedmarket","lodge_ember","lodge_root"]:
		g.dungeon._move(Rooms.centre(id)+Vector3(1.1,0,2.2))
		w._update_weather(.016)
		for j in 12:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join(id+".png"))!=OK:quit(3);return
		print("ROOM_CAPTURE ",id)
	print("HOSPITALITY_VISUAL_PASS")
	quit(0)
