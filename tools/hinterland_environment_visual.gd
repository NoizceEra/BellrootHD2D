extends SceneTree
const W=preload("res://scripts/hinterland_waystations.gd")
const V=preload("res://scripts/wayside_voices.gd")
const H=preload("res://scripts/hinterland_data.gd")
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
	for id in W.CAMPS:
		var off:Vector3=V.OFFSETS[id]
		var rows:Array=H.HOME if id=="chimecross" else H.SKY if id=="cloudgrove" else H.FEN
		for i in 3:
			var row:Array=W.CAMPS[id][i]
			game.dungeon._move(off+Vector3(row[2],0,row[3]+2.0))
			world._update_weather(.016)
			for j in 10:await process_frame
			await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			if shot.save_png(qa.path_join(id+"_station_"+str(i)+".png"))!=OK:quit(3);return
			var c:Vector2=rows[i][1].get_center()
			game.dungeon._move(off+Vector3(c.x,0,c.y+2.0))
			for j in 10:await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(qa.path_join(id+"_district_"+str(i)+".png"))!=OK:quit(3);return
		print("HERITAGE_VISUAL ",id)
	quit(0)
