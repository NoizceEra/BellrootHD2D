extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL")!="":quit(2);return
	print("BOOT_STAGE load")
	var scene:=load("res://main.tscn") as PackedScene
	print("BOOT_STAGE loaded")
	if scene==null:quit(3);return
	var world:=scene.instantiate()
	print("BOOT_STAGE instantiated")
	root.add_child(world)
	print("BOOT_STAGE ready ",world.get("startup_stages"))
	await process_frame
	print("BOOT_STAGE frame")
	world.queue_free()
	await process_frame
	quit(0)
