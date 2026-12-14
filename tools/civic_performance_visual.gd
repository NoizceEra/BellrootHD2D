extends SceneTree
const City=preload("res://scripts/lebellia.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	var w:Node3D=load("res://main.tscn").instantiate();root.add_child(w)
	await process_frame
	var game:Node=w.game
	game.save_path=qa.path_join("visual_scratch.json")
	game.new_game("bellstaff");game.started=true;game.hud.close_menus();game.hud.hide()
	w.arrival.finish();w.arrival.set_process(false)
	game.dungeon._move(City.at(-54,-17))
	w.region_stream.ensure("lebellia")
	await process_frame
	var region:Node3D=w.region_stream.live.lebellia.root
	var commons=region.find_child("TownCommons_lebellia",true,false)
	if commons==null:quit(3);return
	commons.set_process(false);commons.viewer=null
	for i in 2:
		commons.tick(1.2+i*6.0,false)
		for j in 10:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("poetry_turn_"+str(i)+".png"))!=OK:quit(4);return
	var wards=region.find_child("CapitalWardLife",true,false)
	wards.set_process(false)
	game.dungeon._move(wards.actors[0].global_position+Vector3(1.0,0,0))
	wards.tick(2.0,false)
	for j in 10:await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(qa.path_join("ward_greeting.png"))!=OK:quit(4);return
	print("SOCIAL_VISUAL_PASS")
	quit(0)
