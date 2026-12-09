extends SceneTree
## Real native render, isolated QA character; no existing saves.
const Main:=preload("res://main.tscn")
const Fen:=preload("res://scripts/willowmere_fen.gd")
const Lite:=preload("res://scripts/lite.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=0
	var world:=Main.instantiate()
	root.add_child(world)
	var game:Node=world.game
	game.save_path=qa.path_join("preview.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.hide()
	paused=false
	game.player.level=14
	game.dungeon._move(Fen.landing())
	world.set_process(false)
	game.set_process(false)
	game.player.set_physics_process(false)
	for e in game.enemies:
		e.set_physics_process(false)
	world.camera.attributes=null
	var folder:="res://build/qa/ren08"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var results:Array=[]
	for view in [
		[Vector3(0,59,53),Vector3(0,0,0),44.0,"fen-overview.png"],
		[Vector3(4,13,24),Vector3(0,0,10),45.0,"fen-arrival.png"],
		[Vector3(8,11,-2),Vector3(7,0,-10),45.0,"fen-vault.png"]]:
		world.camera.position=Fen.CENTRE+view[0]
		world.camera.look_at(Fen.CENTRE+view[1])
		world.camera.fov=view[2]
		await process_frame
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		results.append(root.get_texture().get_image().save_png(folder+"/"+view[3]))
	print("REN08_NATIVE_PREVIEW ",results)
	world.queue_free()
	await process_frame
	quit(0 if results.all(func(rc):return rc==OK) else 1)
