extends SceneTree
const Hollow=preload("res://scripts/underroot/hushbell.gd")
const Landing=preload("res://scripts/underroot/landing.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var lite:bool="--lite" in OS.get_cmdline_user_args()
	var world:=Hollow.build(lite)
	root.add_child(world)
	var cam:=Landing.decorate_view(world,lite)
	var env:WorldEnvironment
	var sun:DirectionalLight3D
	for child in world.get_children():
		if child is WorldEnvironment:env=child
		if child is DirectionalLight3D:sun=child
	env.environment.background_color=Color("#15131f")
	env.environment.ambient_light_color=Color("#b5b4db")
	env.environment.ambient_light_energy=.62
	sun.light_color=Color("#c6bbef")
	sun.light_energy=.85
	cam.size=31
	cam.position=Vector3(5,27,32)
	cam.look_at(Vector3(0,0,-1))
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			var im:=root.get_texture().get_image()
			var err:=im.save_png(arg.trim_prefix("--capture="))
			print("HUSHBELL_ART_CAPTURE ",im.get_size()," ",err)
			quit(0 if err==OK else 1)
			return
	quit(2)
