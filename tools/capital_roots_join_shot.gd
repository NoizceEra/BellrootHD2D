extends SceneTree
## Placement shot: Lebellia CapitalLivingRoots after in-place join
## (94 meshes -> 3: HighRoots / RootInlays / FacadeVines), real
## runtime, authored-style camera south of the heartroot, 2.5D frame.
## Run: xvfb-run -a godot --rendering-method gl_compatibility \
##   --path . --script res://tools/capital_roots_join_shot.gd -- <out.png>
const Main := preload("res://main.tscn")
const Land := preload("res://scripts/lebellia_landmarks.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if OS.get_environment("BELLROOT_QA_SAVE_ROOT").is_empty() or OS.get_environment("BELLROOT_WORLD_URL") != "":
		quit(2); return
	var w = Main.instantiate()
	root.add_child(w)
	await process_frame
	w.game.choose_class("bellstaff"); w.game.ensure_gear()
	w.region_stream.ensure("lebellia")
	await process_frame
	for child in w.get_children():
		if child is CanvasLayer:
			child.visible = false
	var cam := Camera3D.new()
	cam.position = Land.C + Vector3(0, 26, 52)
	cam.look_at_from_position(cam.position, Land.C + Vector3(0, 2, 0), Vector3.UP)
	cam.fov = 46
	w.add_child(cam)
	cam.current = true
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else "/tmp/capital_roots_join.png"
	for n in 12:
		await process_frame
	root.get_texture().get_image().save_png(out)
	print("capital roots join shot: ", out)
	quit(0)
