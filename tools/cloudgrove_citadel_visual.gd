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
	game.save_path=qa.path_join("citadel_visual_scratch.json")
	game.new_game("hammer");game.started=true;game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	world.arrival.set_process(false);game.hud.visible=false
	game.dungeon._move(City.landing())
	for i in 12:await process_frame
	var art:=world.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("citadel_art"))
	if art.size()!=18:push_error("CITADEL_WORLD_COUNT "+str(art.size()));quit(4);return
	print("CITADEL_WORLD_COUNT ",art.size())
	var camera:=Camera3D.new();world.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.current=true
	var views=[
		["archive",Vector3(20,16,-12),Vector3(0,3,-28),26.0],
		["fortress",Vector3(31,-.7,3),Vector3(0,-2.5,-21),51.0],
		["wisdom",Vector3(137,9,13),Vector3(128,.9,-3),18.0]
	]
	for v in views:
		camera.position=City.CENTRE+v[1];camera.look_at(City.CENTRE+v[2]);camera.size=v[3]
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("citadel_"+v[0]+".png"))!=OK:quit(3);return
		print("CITADEL_CAPTURE ",v[0])
	print("CITADEL_VISUAL_PASS")
	quit(0)
