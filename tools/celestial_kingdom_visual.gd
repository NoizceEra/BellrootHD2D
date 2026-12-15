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
	game.save_path=qa.path_join("celestial_visual_scratch.json")
	game.new_game("hammer");game.started=true;game.hud.close_menus()
	if world.arrival.locked():world.arrival.finish()
	world.arrival.set_process(false);game.hud.visible=false
	game.dungeon._move(City.landing())
	for i in 12:await process_frame
	var camera:=Camera3D.new();world.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.current=true
	var views=[
		["skyhall",Vector3(18,18,-9),Vector3(0,2.7,-25),30.0],
		["cloudbell",Vector3(59,8,14),Vector3(50,1.2,-2),15.0],
		["dewdrift",Vector3(-41,9,13),Vector3(-50,1.0,-3),17.0],
		["zephyr",Vector3(13,14,-30),Vector3(0,2.6,-49),22.0],
		["kitefen",Vector3(12,9,47),Vector3(0,.8,31),20.0]
	]
	for v in views:
		camera.position=City.CENTRE+v[1];camera.look_at(City.CENTRE+v[2]);camera.size=v[3]
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(qa.path_join("celestial_"+v[0]+".png"))!=OK:quit(3);return
		print("CELESTIAL_CAPTURE ",v[0])
	print("CELESTIAL_VISUAL_PASS")
	quit(0)
