extends SceneTree
## Standalone rendered preview: not a reachable Bellroot map.
const Landing=preload("res://scripts/underroot/landing.gd")
const Refuge=preload("res://scripts/underroot/refuge.gd")
func _initialize()->void:
	call_deferred("_run")

func _run()->void:
	var lite:bool="--lite" in OS.get_cmdline_user_args()
	var world:=Refuge.build(lite)
	root.add_child(world)
	Landing.decorate_view(world,lite)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	if image==null or image.is_empty():
		push_error("No rendered frame")
		quit(1)
		return
	var path:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			path=arg.trim_prefix("--capture=")
	if path.is_empty():
		push_error("Missing --capture path")
		quit(1)
		return
	var err:=image.save_png(path)
	print("UNDERROOT_REFUGE_CAPTURE %s %s" % [str(image.get_size()),str(err)])
	quit(0 if err==OK else 1)
