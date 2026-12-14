extends SceneTree
const Daily=preload("res://scripts/town_daily_life.gd")
const Commons=preload("res://scripts/town_commons.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w:Node3D=load("res://main.tscn").instantiate();root.add_child(w)
	await process_frame
	var game:Node=w.game
	game.save_path=qa.path_join("visual_scratch.json")
	game.new_game("bellstaff");game.started=true;game.hud.close_menus();game.hud.hide()
	game.flags["chimecross_intro_seen"]=true;game.flags["cloudgrove_intro_seen"]=true
	w.arrival.finish();w.arrival.set_process(false)
	for id in ["chimecross","lebellia","cloudgrove","willowmere"]:
		var row:Array=Commons.PLACES[id].filter(func(row):return row[0]==Commons.STAGES[id][0])[0]
		var pos:Vector3=Daily.CENTRES[id]+Vector3(row[3]-.5,0,row[4]+2.8)
		game.dungeon._move(pos)
		if id!="chimecross":w.region_stream.ensure(id)
		var host:Node3D=w if id=="chimecross" else w.region_stream.live[id].root
		var life=host.find_child("TownCommons_"+id,true,false)
		if life==null:quit(3);return
		life.set_process(false);life.viewer=null;life.tick(1.2,false)
		w._update_weather(.016)
		for j in 12:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join(id+".png"))!=OK:quit(4);return
		print("MUSIC_CAPTURE ",id)
	print("CIVIC_MUSIC_VISUAL_PASS")
	quit(0)
