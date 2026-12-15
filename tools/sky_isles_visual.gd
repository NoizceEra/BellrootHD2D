extends SceneTree
const Main=preload("res://main.tscn")
const City=preload("res://scripts/cloudgrove.gd")
func _initialize()->void:call_deferred("run")
func run()->void:
	var qa:=OS.get_environment("BELLROOT_QA_SAVE_ROOT")
	if qa.is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="" or DisplayServer.get_name()=="headless":quit(2);return
	var world=Main.instantiate();root.add_child(world)
	await process_frame
	var game=world.game
	game.save_path=qa.path_join("sky_isles_visual_scratch.json")
	game.new_game("hammer");game.started=true;game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	world.arrival.set_process(false);game.hud.visible=false
	game.dungeon._move(City.landing())
	for i in 12:await process_frame
	var camera:=Camera3D.new();world.add_child(camera)
	camera.position=City.CENTRE+Vector3(9,13,47);camera.look_at(City.CENTRE+Vector3(0,-2.4,21))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=36;camera.current=true
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(qa.path_join("sky_isles_landing.png"))!=OK:quit(3);return
	camera.position=City.CENTRE+Vector3(-9,4,43)
	camera.look_at(City.CENTRE+Vector3(-19,-4.5,27))
	camera.size=14
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(qa.path_join("sky_isles_seedfall.png"))!=OK:quit(3);return
	print("SKY_ISLES_VISUAL_PASS")
	quit(0)
