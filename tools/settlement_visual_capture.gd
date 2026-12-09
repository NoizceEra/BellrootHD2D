extends SceneTree
const Rooms:=preload("res://scripts/interiors.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var main: Node3D=load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var game: Node=main.game
	var save_root:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if save_root.is_empty():
		quit(2)
		return
	game.save_path=save_root.path_join("settlement_visual.json")
	game.new_game("bellstaff")
	main.arrival.finish()
	main.arrival.set_process(false)
	game.hud.windows.close()
	for foe in game.enemies:
		foe.process_mode=Node.PROCESS_MODE_DISABLED
	for id in ["silverwind_herbarium"] if "--silverwind" in OS.get_cmdline_user_args() else ["sunleaf_tailor","moonweave_reading","reedwatch_house","amber_seedbank"]:
		for inside in [false,true]:
			game.player.global_position=Rooms.entry_spot(id)+Vector3(0,0,-.8) if inside else Rooms.LIST[id].door+Vector3(0,0,2.5)
			main._follow(1.0)
			main._update_weather(.016)
			game.hud.refresh(.016)
			for frame in 6:
				await process_frame
				await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			var target: String="res://build/qa/settlements/"+id+("_inside" if inside else "_outside")+".png"
			if shot.is_empty() or shot.save_png(target)!=OK:
				push_error("Capture failed "+id)
				quit(1)
				return
			print("SETTLEMENT_SHOT "+target)
	print("SETTLEMENT_VISUAL_PASS")
	quit(0)
