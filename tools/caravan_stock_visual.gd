extends SceneTree
const Merchants=preload("res://scripts/hinterland_merchants.gd")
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
	for id in Merchants.ROUTES:
		var stream:String="willowmere_fen" if id=="willowmere" else id
		if id!="chimecross":w.region_stream.ensure(stream)
		var g=w.find_child("HinterlandMerchant_"+id,true,false)
		if g==null:quit(3);return
		g.set_process(false);g.tick(0.0)
		game.dungeon._move(g.global_position+Vector3(-1.35,0,2.2))
		w._update_weather(.016)
		for j in 12:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join(id+".png"))!=OK:quit(4);return
		print("CARAVAN_CAPTURE ",id)
	print("CARAVAN_VISUAL_PASS")
	quit(0)
