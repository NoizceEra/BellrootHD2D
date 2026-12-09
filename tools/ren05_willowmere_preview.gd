extends SceneTree
## Native visual review only; never opens an existing character save.
const Main := preload("res://main.tscn")
const Willow := preload("res://scripts/willowmere.gd")
const Lite := preload("res://scripts/lite.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var qa := OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty():
		quit(2)
		return
	Lite.cached=0
	var world := Main.instantiate()
	root.add_child(world)
	var game: Node = world.game
	game.save_path=qa.path_join("preview.json")
	game.new_game("bellstaff")
	game.started=true
	game.hud.hide()
	paused=false
	game.player.level=12
	game.dungeon._move(Willow.landing())
	world.set_process(false)
	game.set_process(false)
	game.player.set_physics_process(false)
	world.camera.attributes=null
	var folder:="res://build/qa/ren05"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	world.camera.position=Willow.CENTRE+Vector3(0,53,51)
	world.camera.look_at(Willow.CENTRE+Vector3(0,0,-1))
	world.camera.fov=39.0
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var result:=root.get_texture().get_image().save_png(folder+"/reedgate-overview.png")
	world.camera.position=Willow.CENTRE+Vector3(0,11,23)
	world.camera.look_at(Willow.CENTRE+Vector3(0,0,9))
	world.camera.fov=45.0
	await process_frame
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var close_result:=root.get_texture().get_image().save_png(folder+"/reedgate-arrival.png")
	print("REN05_NATIVE_PREVIEW ",result," ",close_result)
	world.queue_free()
	await process_frame
	quit(0 if result==OK and close_result==OK else 1)
